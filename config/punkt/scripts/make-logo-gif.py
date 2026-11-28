#!/usr/bin/env python3
"""Builds ~/.config/fastfetch/punkt-logo.gif: the dot logo morphing
Arch -> letters of NAME (from fetch.py) -> Arch, looping forever.

kitty plays the GIF by itself, so the shell is never blocked.
Change NAME / the shapes in fetch.py, then run this again.
"""
import os, subprocess, sys, tempfile
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import fetch as F

LIGHT = len(sys.argv) > 1 and sys.argv[1] == "light"     # make-logo-gif.py [light]
OUT = os.path.expanduser("~/.config/fastfetch/punkt-logo-%s.gif" % ("light" if LIGHT else "dark"))
BG, DOT = ("#ffffff", "#121212") if LIGHT else ("#000000", "#ededed")
CELL, R, RR = 40, 8.5, 9.5          # dot spacing, white radius, red radius (px)
MX, MY = 30, 20                      # margins
W, H = MX * 2 + (F.W - 1) * CELL, MY * 2 + (F.H - 1) * CELL
HOLD_ARCH, HOLD, MORPH_FRAMES, FRAME_CS = 160, 70, 9, 4   # centiseconds / frames

def ease(t): return t * t * (3 - 2 * t)

def svg(white, red):
    s = f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}"><rect width="{W}" height="{H}" fill="{BG}"/>'
    for x, y in white:
        s += f'<circle cx="{MX + x * CELL:.1f}" cy="{MY + y * CELL:.1f}" r="{R}" fill="{DOT}"/>'
    if red:
        s += f'<circle cx="{MX + red[0] * CELL:.1f}" cy="{MY + red[1] * CELL:.1f}" r="{RR}" fill="#e0261c"/>'
    return s + "</svg>"

def mix(a, b, t): return (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t)

names = ["arch"] + [c for c in F.NAME.upper() if c in F.SHAPES]
frames = []   # (white points, red point, delay in cs)
for i, n in enumerate(names):
    a, b = F.SHAPES[n], F.SHAPES[names[(i + 1) % len(names)]]
    wa, ra = F.points(a); wb, rb = F.points(b)
    frames.append((wa, ra, HOLD_ARCH if n == "arch" else HOLD))
    for k in range(1, MORPH_FRAMES + 1):
        t = ease(k / (MORPH_FRAMES + 1))
        if a == b:                               # same letter twice: breathe in and out
            c = ra or (3, 3.5)
            amt = 0.55 * (1 - abs(2 * (k / (MORPH_FRAMES + 1)) - 1))
            frames.append(([mix(p, c, amt) for p in wa], ra, FRAME_CS))
        else:
            pairs = F.pair(wa, wb)
            red = mix(ra, rb, t) if ra and rb else (ra or rb)
            frames.append(([mix(s, d, t) for s, d in pairs], red, FRAME_CS))

with tempfile.TemporaryDirectory() as tmp:
    cmd = ["magick", "-loop", "0"]
    for i, (w, r, d) in enumerate(frames):
        sp, pp = os.path.join(tmp, f"{i:03d}.svg"), os.path.join(tmp, f"{i:03d}.png")
        open(sp, "w").write(svg(w, r))
        subprocess.run(["rsvg-convert", sp, "-o", pp], check=True)
        cmd += ["-delay", str(d), pp]
    cmd += [OUT]   # full frames (no layer optimising) so every player draws them the same
    subprocess.run(cmd, check=True)
print(OUT, f"{len(frames)} frames, {sum(f[2] for f in frames) / 100:.1f}s per loop, {W}x{H}px")
