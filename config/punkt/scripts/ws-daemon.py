#!/usr/bin/env python3
"""Punkt workspace state for the bar.

Waybar's own Hyprland workspace buttons cannot switch workspaces on
Hyprland 0.57 (they still send the old dispatch syntax), so the bar uses one
small module per workspace instead. This daemon listens to Hyprland's event
socket, writes the state of workspaces 1-9 to $XDG_RUNTIME_DIR/punkt-ws and
pokes Waybar (signal RTMIN+8) to redraw.

States: focused | visible | occupied | empty | hidden
"""
import fcntl, json, os, socket, subprocess, sys, time

RT = os.environ.get("XDG_RUNTIME_DIR", "/tmp")
STATE = os.path.join(RT, "punkt-ws")
ALWAYS = 5   # workspaces 1..ALWAYS are always drawn (hollow when empty)
LAST = 9

lock = open(os.path.join(RT, "punkt-ws.lock"), "w")
try:
    fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
except OSError:
    sys.exit(0)

def hypr(*args):
    try:
        return json.loads(subprocess.run(["hyprctl", "-j", *args], capture_output=True, text=True, timeout=3).stdout)
    except Exception:
        return None

def update():
    mons, wss = hypr("monitors"), hypr("workspaces")
    if mons is None or wss is None:
        return
    focused = {m["activeWorkspace"]["id"] for m in mons if m.get("focused")}
    visible = {m["activeWorkspace"]["id"] for m in mons}
    occupied = {w["id"] for w in wss if w.get("windows", 0) > 0}
    out = []
    for i in range(1, LAST + 1):
        if i in focused:    s = "focused"
        elif i in visible:  s = "visible"
        elif i in occupied: s = "occupied"
        elif i <= ALWAYS:   s = "empty"
        else:               s = "hidden"
        out.append(s)
    line = " ".join(out)
    try:
        if open(STATE).read().strip() == line:
            return
    except OSError:
        pass
    tmp = STATE + ".tmp"
    open(tmp, "w").write(line + "\n")
    os.replace(tmp, STATE)
    subprocess.run(["pkill", "-RTMIN+8", "-x", "waybar"])

EVENTS = ("workspace", "focusedmon", "createworkspace", "destroyworkspace", "moveworkspace",
          "openwindow", "closewindow", "movewindow", "monitoradded", "monitorremoved")

while True:
    sig = os.environ.get("HYPRLAND_INSTANCE_SIGNATURE", "")
    path = os.path.join(RT, "hypr", sig, ".socket2.sock")
    try:
        s = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
        s.connect(path)
    except OSError:
        time.sleep(2)
        continue
    update()
    buf = b""
    while True:
        try:
            data = s.recv(4096)
        except OSError:
            break
        if not data:
            break
        buf += data
        *lines, buf = buf.split(b"\n")
        if any(l.split(b">>", 1)[0].decode(errors="ignore").rstrip("v2") in EVENTS for l in lines):
            time.sleep(0.03)
            update()
    time.sleep(1)
