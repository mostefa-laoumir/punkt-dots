#!/usr/bin/env python3
"""Punkt system banner with an animated dot logo.

Prints the fastfetch info next to a dot-matrix logo that morphs
Arch -> M -> O -> O -> S -> T -> Y -> Arch, once, then hands over to the
prompt. Typing anything skips the animation (the keys are not lost).

  fetch.py            normal use (from ~/.zshrc)
  fetch.py --static   no animation
  fetch.py --frames   print every frame as text (for checking the shapes)
"""
import os, select, subprocess, sys, time

NAME = "MOOSTY"          # letters shown between the two Arch logos
HOLD = 0.30              # seconds each shape stays
STEP = 0.045             # seconds per in-between frame
STEPS = 4                # in-between frames per morph

CONFIG = os.path.expanduser("~/.config/fastfetch/config-punkt.jsonc")
WHITE, DIM, RED, OFF = "\x1b[38;2;237;237;237m", "\x1b[38;2;110;110;110m", "\x1b[38;2;224;38;28m", "\x1b[0m"
W, H = 7, 8              # dot grid
PAD, GAP = 4, 6          # spaces left of the logo / between logo and text

# '#' white dot, 'r' the one red dot
SHAPES = {
    "arch": ["...#...", "...#...", "..#.#..", "..#.#..", ".#...#.", ".#.r.#.", "#.....#", "###.###"],
    "M": ["#.....#", "##...##", "#.#.#.#", "#..r..#", "#.....#", "#.....#", "#.....#", "#.....#"],
    "O": ["..###..", ".#...#.", "#.....#", "#..r..#", "#.....#", "#.....#", ".#...#.", "..###.."],
    "S": [".#####.", "#.....#", "#......", ".##r##.", "......#", "......#", "#.....#", ".#####."],
    "T": ["###r###", "...#...", "...#...", "...#...", "...#...", "...#...", "...#...", "...#..."],
    "Y": ["#.....#", "#.....#", ".#...#.", "..#.#..", "...r...", "...#...", "...#...", "...#..."],
    "A": ["..###..", ".#...#.", "#.....#", "#.....#", "###r###", "#.....#", "#.....#", "#.....#"],
    "B": ["#####..", "#....#.", "#....#.", "###r##.", "#.....#", "#.....#", "#.....#", "######."],
    "C": [".#####.", "#.....#", "#......", "r......", "#......", "#......", "#.....#", ".#####."],
    "D": ["#####..", "#....#.", "#.....#", "#..r..#", "#.....#", "#.....#", "#....#.", "#####.."],
    "E": ["#######", "#......", "#......", "###r#..", "#......", "#......", "#......", "#######"],
    "F": ["#######", "#......", "#......", "###r#..", "#......", "#......", "#......", "#......"],
    "G": [".#####.", "#.....#", "#......", "#..r###", "#.....#", "#.....#", "#.....#", ".#####."],
    "H": ["#.....#", "#.....#", "#.....#", "###r###", "#.....#", "#.....#", "#.....#", "#.....#"],
    "I": ["###r###", "...#...", "...#...", "...#...", "...#...", "...#...", "...#...", "#######"],
    "J": ["..###r#", ".....#.", ".....#.", ".....#.", ".....#.", "#....#.", "#....#.", ".####.."],
    "K": ["#....#.", "#...#..", "#..#...", "##r....", "#..#...", "#...#..", "#....#.", "#.....#"],
    "L": ["#......", "#......", "#......", "#......", "#......", "#......", "#......", "r######"],
    "N": ["#.....#", "##....#", "#.#...#", "#..r..#", "#...#.#", "#....##", "#.....#", "#.....#"],
    "P": ["######.", "#.....#", "#.....#", "###r##.", "#......", "#......", "#......", "#......"],
    "Q": ["..###..", ".#...#.", "#.....#", "#..r..#", "#.....#", "#...#.#", ".#...#.", "..###.#"],
    "R": ["######.", "#.....#", "#.....#", "###r##.", "#..#...", "#...#..", "#....#.", "#.....#"],
    "U": ["#.....#", "#.....#", "#.....#", "#..r..#", "#.....#", "#.....#", "#.....#", ".#####."],
    "V": ["#.....#", "#.....#", "#.....#", ".#...#.", ".#...#.", "..#.#..", "..#.#..", "...r..."],
    "W": ["#.....#", "#.....#", "#.....#", "#.....#", "#..r..#", "#.#.#.#", "##...##", "#.....#"],
    "X": ["#.....#", ".#...#.", "..#.#..", "...r...", "...#...", "..#.#..", ".#...#.", "#.....#"],
    "Z": ["#######", ".....#.", "....#..", "...r...", "..#....", ".#.....", "#......", "#######"],
}

def points(shape):
    """-> (list of white (x, y), red (x, y) or None)"""
    white, red = [], None
    for y, row in enumerate(shape):
        for x, c in enumerate(row):
            if c == "#": white.append((x, y))
            elif c == "r": red = (x, y)
    return white, red

def pair(src, dst):
    """Match every source dot to a target dot (nearest first); extras share."""
    if not src or not dst:
        return []
    d2 = lambda a, b: (a[0] - b[0]) ** 2 + (a[1] - b[1]) ** 2
    cand = sorted((d2(s, t), i, j) for i, s in enumerate(src) for j, t in enumerate(dst))
    used_s, used_t, out = set(), set(), []
    for _, i, j in cand:
        if i not in used_s and j not in used_t:
            used_s.add(i); used_t.add(j); out.append((src[i], dst[j]))
    for i, s in enumerate(src):
        if i not in used_s: out.append((s, min(dst, key=lambda t: d2(s, t))))
    for j, t in enumerate(dst):
        if j not in used_t: out.append((min(src, key=lambda s: d2(s, t)), t))
    return out

def lerp(a, b, f):
    return (round(a[0] + (b[0] - a[0]) * f), round(a[1] + (b[1] - a[1]) * f))

def frames_between(a, b):
    """In-between frames as dicts {(x, y): colour}."""
    wa, ra = points(a); wb, rb = points(b)
    out = []
    if a == b:   # same letter twice: pull in towards the red dot and back out
        c = ra or (3, 3.5)
        for f in (0.35, 0.6, 0.35):
            fr = {lerp(p, c, f): DIM for p in wa}
            if ra: fr[ra] = RED
            out.append(fr)
        return out
    pairs = pair(wa, wb)
    for k in range(1, STEPS + 1):
        f = k / (STEPS + 1)
        fr = {lerp(s, t, f): DIM for s, t in pairs}
        if ra and rb: fr[lerp(ra, rb, f)] = RED
        elif ra or rb: fr[ra or rb] = RED
        out.append(fr)
    return out

def still(shape):
    w, r = points(shape)
    fr = {p: WHITE for p in w}
    if r: fr[r] = RED
    return fr

def render(fr):
    """Frame -> list of H strings, each exactly W*2-1 cells wide."""
    rows = []
    for y in range(H):
        s = ""
        for x in range(W):
            c = fr.get((x, y))
            s += (c + "●" + OFF) if c else " "
            if x < W - 1: s += " "
        rows.append(s)
    return rows

def sequence():
    names = ["arch"] + [ch for ch in NAME.upper() if ch in SHAPES] + ["arch"]
    seq = []   # (frame, delay)
    for i, n in enumerate(names):
        seq.append((still(SHAPES[n]), HOLD if 0 < i < len(names) - 1 else 0.12))
        if i < len(names) - 1:
            seq += [(fr, STEP) for fr in frames_between(SHAPES[n], SHAPES[names[i + 1]])]
    return seq

def info_lines():
    try:
        out = subprocess.run(["fastfetch", "-c", CONFIG, "--logo", "none", "--pipe", "false"],
                             capture_output=True, text=True, timeout=5).stdout
        return out.rstrip("\n").split("\n")
    except Exception:
        return []

def main():
    if "--frames" in sys.argv:
        for fr, d in sequence():
            print("\n".join(render(fr)), f"\n-- {d}s")
        return
    info = info_lines()
    logo = render(still(SHAPES["arch"]))
    top = 1                                    # blank line above the logo
    n = max(len(info), top + H)
    blank = " " * (W * 2 - 1)
    out = []
    for i in range(n):
        cell = logo[i - top] if top <= i < top + H else blank
        out.append(" " * PAD + cell + " " * GAP + (info[i] if i < len(info) else ""))
    sys.stdout.write("\n".join(out) + "\n")
    sys.stdout.flush()

    if "--static" in sys.argv or not (sys.stdout.isatty() and sys.stdin.isatty()):
        return
    try:
        rows = os.get_terminal_size().lines
    except OSError:
        return
    if rows < n + 2:
        return

    import termios
    fd = sys.stdin.fileno()
    old = termios.tcgetattr(fd)
    new = termios.tcgetattr(fd)
    new[3] &= ~(termios.ICANON | termios.ECHO)   # see keys at once, do not echo them
    w = sys.stdout.write
    try:
        termios.tcsetattr(fd, termios.TCSANOW, new)
        w("\x1b[?25l")
        for fr, delay in sequence():
            lines = render(fr)
            buf = "\x1b7"
            for r, line in enumerate(lines):
                up = n - (top + r)
                buf += f"\x1b8\x1b[{up}A\r\x1b[{PAD}C{line}"
            buf += "\x1b8"
            w(buf); sys.stdout.flush()
            if select.select([fd], [], [], delay)[0]:   # a key is waiting: stop, leave it for the shell
                break
    except KeyboardInterrupt:
        pass
    finally:
        lines = render(still(SHAPES["arch"]))
        buf = "\x1b7"
        for r, line in enumerate(lines):
            buf += f"\x1b8\x1b[{n - (top + r)}A\r\x1b[{PAD}C{line}"
        w(buf + "\x1b8\x1b[?25h"); sys.stdout.flush()
        termios.tcsetattr(fd, termios.TCSANOW, old)

if __name__ == "__main__":
    main()
