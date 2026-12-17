import os
import subprocess
import tempfile
import json
from pathlib import Path
from select import select

with tempfile.TemporaryDirectory() as tmp:
    path=Path(tmp)
    (path/'test wall.png').touch()
    child=subprocess.Popen(['python3','-u',str(Path(__file__).resolve().parents[1]/'teyvat/backend.py')],
        env=dict(os.environ,XDG_CONFIG_HOME=tmp,TEYVAT_WALLS=tmp),stdin=-1,stdout=-1,bufsize=0)
    try:
        assert json.loads(child.stdout.readline())=={'prefs':{}}
        child.stdin.write(b'["save",{"region":4}]\n["gallery",null]\n')
        received={}
        while not {'images','cpu','ram','battery','volume','wifi','light'} <= received.keys():
            assert select([child.stdout],[],[],12)[0],received
            received.update(json.loads(child.stdout.readline()))
        assert received['images']==[(path/'test wall.png').as_uri()]
        assert json.loads((path/'teyvatshell/preferences.json').read_text())=={'region':4}
    finally:
        child.stdin.close()
        child.wait(timeout=5)
    assert child.returncode==0
    print('Bridge and settings passed')
