#!/usr/bin/env python3
"""Generate the Punkt wallpapers (SVG -> PNG via rsvg-convert).

  make-wallpapers.py          dark set  -> ~/Pictures/wallpapers/punkt/
  make-wallpapers.py light    light set -> ~/Pictures/wallpapers/punkt/light/
The light set is the dark one with every grey inverted (same rule as theme.sh).
"""
import math, os, re, subprocess, sys

LIGHT = len(sys.argv) > 1 and sys.argv[1] == "light"
OUT = os.path.expanduser("~/Pictures/wallpapers/punkt" + ("/light" if LIGHT else ""))
FG, RED = "#ededed", "#e0261c"

def themed(svg):
    """Invert greys (#000 <-> #fff ...) for the light set; red is left alone."""
    if not LIGHT:
        return svg
    def flip(m):
        h = m.group(1)
        if len(h) == 3: h = "".join(c * 2 for c in h)
        r, g, b = (int(h[i:i + 2], 16) for i in (0, 2, 4))
        if max(r, g, b) - min(r, g, b) > 8: return m.group(0)
        return "#%02x%02x%02x" % (255 - r, 255 - g, 255 - b)
    return re.sub(r"#([0-9a-fA-F]{6}|[0-9a-fA-F]{3})(?![0-9a-fA-F])", flip, svg)

def dots_on_circle(cx, cy, r, step, start=0.0, end=360.0):
    n = max(1, round(2 * math.pi * r / step))
    pts = []
    for i in range(n):
        a = 360.0 * i / n
        if start <= a <= end:
            t = math.radians(a - 90)
            pts.append((cx + r * math.cos(t), cy + r * math.sin(t)))
    return pts

def circles(pts, r, fill):
    return "".join(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{r}" fill="{fill}"/>' for x, y in pts)

def base(w, h):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">'
            f'<defs><pattern id="g" width="24" height="24" patternUnits="userSpaceOnUse">'
            f'<circle cx="12" cy="12" r="1.3" fill="#1c1c1c"/></pattern></defs>'
            f'<rect width="{w}" height="{h}" fill="#000"/><rect width="{w}" height="{h}" fill="url(#g)"/>')

def rings(w, h):
    cx, cy = w * 0.5, h * 0.5
    s = base(w, h)
    for r, col in ((150, "#3a3a3a"), (250, "#3a3a3a"), (350, "#3a3a3a"), (450, "#272727")):
        s += circles(dots_on_circle(cx, cy, r, 15.7), 2.6, col)
    s += circles(dots_on_circle(cx, cy, 250, 15.7, 0, 120), 3.2, FG)
    s += circles(dots_on_circle(cx, cy, 350, 15.7, 270, 330), 3.2, FG)
    ex, ey = dots_on_circle(cx, cy, 250, 15.7, 0, 120)[-1]
    s += f'<circle cx="{ex:.1f}" cy="{ey:.1f}" r="11" fill="{RED}"/><circle cx="{cx}" cy="{cy}" r="7" fill="{FG}"/>'
    return s + "</svg>"

def grid(w, h):
    s = base(w, h)
    x, y = round(w * 0.5 / 24) * 24 + 12, round(h * 0.5 / 24) * 24 + 12
    s += f'<circle cx="{x}" cy="{y}" r="5" fill="{RED}"/>'
    return s + "</svg>"

def arc(w, h):
    cx, cy = w * 0.5, h * 1.05
    s = base(w, h)
    for i, r in enumerate(range(260, 261 + 9 * 60, 60)):
        col = FG if i == 4 else ("#333333" if i < 7 else "#232323")
        s += circles(dots_on_circle(cx, cy, r, 15.7), 3.0 if i == 4 else 2.4, col)
    pts = [p for p in dots_on_circle(cx, cy, 500, 15.7) if p[1] < h]
    px, py = pts[int(len(pts) * 0.62)]
    s += f'<circle cx="{px:.1f}" cy="{py:.1f}" r="11" fill="{RED}"/>'
    return s + "</svg>"

os.makedirs(OUT, exist_ok=True)
def plain(w, h):   # dots only; the live desktop clock draws on top of this
    return base(w, h) + "</svg>"

for name, fn in (("rings", rings), ("grid", grid), ("arc", arc), ("plain", plain)):
    for w, h in ((1920, 1080), (2560, 1080)):
        svg = os.path.join(OUT, f".{name}-{w}x{h}.svg")
        png = os.path.join(OUT, f"punkt-{name}-{w}x{h}.png")
        open(svg, "w").write(themed(fn(w, h)))
        subprocess.run(["rsvg-convert", svg, "-o", png], check=True)
        os.remove(svg)
        print(png)
