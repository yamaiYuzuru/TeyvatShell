"""Line-delimited JSON bridge. Never execute commands supplied by the UI."""
import asyncio as a
import json
import os
import re
import sys
from pathlib import Path

root = Path('/sys/class')
config = Path(os.getenv('XDG_CONFIG_HOME') or Path.home()/'.config')/'teyvatshell'
walls = Path(os.getenv('TEYVAT_WALLS') or Path.home()/'Pictures/Wallpapers').expanduser().absolute()
last = {}
previous = None


def emit(**values):
    diff = {k:v for k,v in values.items() if last.get(k, object()) != v}
    if diff:
        print(json.dumps(diff), flush=True)
        last.update(diff)


def error(msg):
    print(msg, file=sys.stderr, flush=True)
    last.pop('error', None)
    emit(error=str(msg)[:180])


async def run(*cmd, quiet=False, limit=5):
    try:
        p = await a.create_subprocess_exec(*cmd, stdout=-1, stderr=-1, env=dict(os.environ, LC_ALL='C'))
        try:
            out, err = await a.wait_for(p.communicate(), limit)
        except TimeoutError:
            p.kill()
            await p.wait()
            raise RuntimeError(cmd[0]+' timed out')
        if p.returncode:
            raise RuntimeError(err.decode(errors='replace').strip() or cmd[0]+' failed')
        return out.decode(errors='replace').strip()
    except (OSError, RuntimeError) as exc:
        if not quiet:
            error(exc)
        return ''


def read(path):
    try:
        return path.read_text().strip()
    except OSError:
        return ''


def stats():
    global previous
    ticks = list(map(int, read(Path('/proc/stat')).splitlines()[0].split()[1:9]))
    total, idle = sum(ticks), sum(ticks[3:5])
    cpu = '…'
    if previous and total > previous[0]:
        cpu = str(round(100*(1-(idle-previous[1])/(total-previous[0]))))+'%'
    previous = total, idle
    mem = dict(re.findall(r'^(\w+):\s+(\d+)',read(Path('/proc/meminfo')),re.M))
    ram = str(round(100*(1-int(mem['MemAvailable'])/int(mem['MemTotal']))))+'%'
    temps = []
    for chip in (root/'hwmon').glob('hwmon*'):
        if read(chip/'name') in ['coretemp','k10temp','zenpower','cpu_thermal','acpitz']:
            temps.extend(int(v) for f in chip.glob('temp*_input') if (v:=read(f)).isdigit() and 0<int(v)<150000)
    batteries = [read(f/'capacity')+'% '+read(f/'status') for f in (root/'power_supply').glob('*') if read(f/'type')=='Battery']
    gpu = [v+'%' for f in root.glob('drm/card*/device/gpu_busy_percent') if (v:=read(f)).isdigit()]
    return dict(cpu=cpu,ram=ram,temp=str(round(max(temps)/1000))+' °C' if temps else '—',
                gpu=', '.join(gpu) or '—',battery=', '.join(batteries) or '—')


sink, mic = '@DEFAULT_AUDIO_SINK@','@DEFAULT_AUDIO_SOURCE@'


async def audio():
    vol, inp = await a.gather(*(run('wpctl','get-volume',dev,quiet=True) for dev in (sink,mic)))
    emit(volume=round(float(vol.split()[1])*100) if vol.startswith('Volume:') else -1,
         muted='MUTED' in vol, microphone=('Muted' if 'MUTED' in inp else 'On') if inp else '—')


async def watch_audio():
    while True:
        await audio()
        proc = None
        try:
            proc = await a.create_subprocess_exec('pactl','subscribe',stdout=-1,stderr=-3,
                                                   env=dict(os.environ,LC_ALL='C'))
            while line:=await proc.stdout.readline():
                if any(dev in line for dev in (b'on sink ',b'on source ',b'on server ')):
                    await a.sleep(.05)
                    await audio()
            await proc.wait()
        except OSError:
            pass
        finally:
            if proc and proc.returncode is None:
                proc.terminate()
                await proc.wait()
        await a.sleep(8)


async def backlight():
    lights = sorted((root/'backlight').glob('*'))
    light = -1
    if lights:
        cur, high = (read(lights[0]/n) for n in ('brightness','max_brightness'))
        if cur.isdigit() and high.isdigit() and int(high):
            light = round(100*int(cur)/int(high))
    emit(light=light)


async def radios():
    wifi, net, bt = await a.gather(run('nmcli','radio','wifi',quiet=True),
        run('nmcli','-t','--escape','no','-f','NAME','connection','show','--active',quiet=True),
        run('bluetoothctl','show',quiet=True))
    emit(wifi=wifi or '—',network=next((x for x in net.splitlines() if x!='lo'),'Offline'),
         bluetooth=('on' if 'Powered: yes' in bt else 'off') if 'Powered:' in bt else '—')


def gallery():
    return [p.as_uri() for p in sorted(walls.glob('*')) if p.suffix.lower() in ('.png','.jpg','.jpeg','.webp') and p.is_file()]


def save(data):
    config.mkdir(parents=True,exist_ok=True)
    tmp = config/'preferences.tmp'
    current = config/'preferences.json'
    if current.is_file() and not (config/'preferences.previous').exists():
        (config/'preferences.previous').write_bytes(current.read_bytes())
    tmp.write_text(json.dumps(data,indent=2))
    tmp.replace(config/'preferences.json')


async def action(key, value):
    if key=='save':
        save(value)
    elif key=='gallery':
        emit(images=gallery())
    elif key in ('volume','light'):
        amount = str(max(1 if key=='light' else 0,min(100,int(value))))+'%'
        if key=='volume':
            await run('wpctl','set-volume',sink,amount)
        else:
            await run('brightnessctl','-c','backlight','set',amount)
        await (audio() if key=="volume" else backlight())
    elif key in ('mute','mic'):
        await run('wpctl','set-mute',sink if key=='mute' else mic,'toggle')
        await audio()
    elif key in ('wifi','bluetooth'):
        state = 'off' if last.get(key) in ('enabled','on') else 'on'
        await run(*(['nmcli','radio','wifi',state] if key=='wifi' else ['bluetoothctl','power',state]))
        await radios()
    elif key in ('poweroff','reboot','suspend'):
        await run('systemctl',key)
    elif key=='logout':
        await run('hyprctl','dispatch','exit')
    elif key=='workspace':
        await run('hyprctl','dispatch','workspace',str(int(value)))
    elif key=='lock':
        p = await a.create_subprocess_exec('hyprlock','-c',str(Path(__file__).with_name('lock.conf')),stdout=sys.stderr)
        if await p.wait():
            error('hyprlock failed. See shell log.')


async def repeat(fn, delay):
    while True:
        try:
            await fn()
        except Exception as exc:
            print(exc,file=sys.stderr)
        await a.sleep(delay)


async def monitor():
    values = stats()
    if values['gpu']=='—' and os.getenv('TEYVAT_NVIDIA')=='1':
        v = await run('nvidia-smi','--query-gpu=utilization.gpu','--format=csv,noheader',quiet=True)
        values['gpu'] = v.replace('\n',', ') or '—'
    emit(**values)


async def handle(line):
    try:
        await action(*json.loads(line))
    except Exception as exc:
        error(exc)


async def main():
    try:
        prefs = json.loads(read(config/'preferences.json') or '{}')
        if not isinstance(prefs,dict):
            raise ValueError('Expected JSON object')
    except ValueError as exc:
        error(exc)
        prefs = {}
    emit(prefs=prefs)
    jobs = {a.create_task(repeat(fn,t)) for fn,t in [(monitor,4),(backlight,.6),(watch_audio,8),(radios,15)]}
    while line:=await a.to_thread(sys.stdin.readline):
        task = a.create_task(handle(line))
        jobs.add(task)
        task.add_done_callback(jobs.discard)


if __name__=='__main__':
    a.run(main())
