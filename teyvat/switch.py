"""Switch only the two known Quickshell configs on this display."""
import fcntl
import json
import os
from pathlib import Path
import subprocess as sp
import sys
import time

root = Path(os.getenv("XDG_CONFIG_HOME") or Path.home()/".config")/"quickshell"
configs = {name:(root/name/"shell.qml").resolve() for name in ("teyvat","sekaipop")}


def instances():
    # --all crosses display boundaries. Query each config on this display instead.
    found = {}
    for name,path in configs.items():
        if not path.is_file():
            continue
        result = sp.run(["qs","list","-c",name,"--json"], capture_output=True,
                        text=True, timeout=4, check=True)
        output = result.stdout.strip()
        if not output or output.startswith("No running instances"):
            continue
        for row in json.loads(output):
            if Path(row["config_path"]).resolve()==path:
                found[row["id"]] = name
    return found


def stop(ids):
    for identifier in ids:
        sp.run(["qs","kill","--id",identifier], timeout=5, check=True)
    for _ in range(25):
        if not set(ids).intersection(instances()):
            return
        time.sleep(.12)
    raise RuntimeError("The previous shell is still running.")


def start(name):
    with open(Path(os.environ["XDG_RUNTIME_DIR"])/"teyvat-switch.log","a") as log:
        proc = sp.Popen(["qs","-c",name], start_new_session=True, stdin=sp.DEVNULL,
                        stdout=log, stderr=sp.STDOUT, close_fds=True)
    for _ in range(40):
        time.sleep(.2)
        if proc.poll() is not None:
            break
        if name in instances().values():
            time.sleep(1)
            if proc.poll() is None and name in instances().values():
                return
            break
    if proc.poll() is None:
        proc.terminate()
        proc.wait(timeout=4)
    raise RuntimeError(f"{name} failed. See $XDG_RUNTIME_DIR/teyvat-switch.log")


def switch(target):
    if target!="hyprland" and (target not in configs or not configs[target].is_file()):
        raise RuntimeError(f"Missing config for {target}")
    current = instances()
    others = {k:v for k,v in current.items() if v!=target}
    if others:
        stop(others)
    if target=="hyprland" or target in current.values():
        return
    try:
        start(target)
    except Exception:
        if others and not instances():
            start(next(iter(others.values())))
        raise


if __name__=="__main__":
    try:
        with open(Path(os.environ["XDG_RUNTIME_DIR"])/"teyvat-switch.lock","a") as lock:
            fcntl.flock(lock,fcntl.LOCK_EX | fcntl.LOCK_NB)
            switch(sys.argv[1])
    except Exception as exc:
        sys.exit(str(exc))
