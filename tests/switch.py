"""Simulate the Quickshell CLI without touching a running desktop."""
from pathlib import Path
import tempfile
import subprocess
import os

script = Path(__file__).resolve().parents[1]/"teyvat/switch.py"
with tempfile.TemporaryDirectory() as tmp:
    root = Path(tmp)
    env = dict(os.environ, XDG_RUNTIME_DIR=tmp, XDG_CONFIG_HOME=tmp, PATH=tmp+":"+os.environ["PATH"])
    for name in ("teyvat","sekaipop","other"):
        dest = root/"quickshell"/name
        dest.mkdir(parents=True)
        (dest/"shell.qml").touch()
    (root/"qs").write_text('''#!/usr/bin/env python3
from pathlib import Path
import sys, json, os, time
r=Path(os.environ["XDG_RUNTIME_DIR"])
args=sys.argv[1:]
if args[0]=="list":
    assert args[1]=="-c" and args[3]=="--json"
    n=args[2]
    print(json.dumps([{"id":n,"config_path":str(r/"quickshell"/n/"shell.qml")}] if (r/n).exists() else []))
elif args[0]=="kill":
    assert args[1]=="--id"
    (r/args[2]).unlink()
else:
    assert args[0]=="-c"
    if args[1]==os.getenv("FAIL"):sys.exit(1)
    f=r/args[1]
    f.touch()
    for _ in range(120):
        if not f.exists():break
        time.sleep(.1)
''')
    (root/"qs").chmod(0o755)
    (root/"other").touch()
    (root/"teyvat").touch()

    def check(target, expected, fail=""):
        result = subprocess.run(["python3",str(script),target],env=dict(env,FAIL=fail),timeout=10)
        assert bool(result.returncode)==bool(fail)
        assert (root/"other").exists()
        assert {k for k in ("teyvat","sekaipop") if (root/k).exists()}==set(expected)

    check("sekaipop",["sekaipop"])
    check("sekaipop",["sekaipop"])
    check("hyprland",[])
    check("teyvat",["teyvat"])
    check("sekaipop",["teyvat"],"sekaipop")
    (root/"quickshell/sekaipop/shell.qml").unlink()
    check("sekaipop",["teyvat"],"missing")
    check("hyprland",[])
    print("Session switching passed")
