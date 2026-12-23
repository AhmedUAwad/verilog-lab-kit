"""Draw signals from a VCD file as an SVG waveform. No packages needed.

    python wave.py build/counter.vcd clk en q tick --end 260 -o counter.svg
"""
import argparse
from html import escape
from pathlib import Path


def read_vcd(path):
    """Return ({name: [(time, value), ...]}, last_time). The outermost signal of each name wins."""
    ids, waves, now, depth = {}, {}, 0, 0
    best = {}
    for line in Path(path).read_text().splitlines():
        part = line.split()
        if not part:
            continue
        if part[0] == "$scope":
            depth += 1
        elif part[0] == "$upscope":
            depth -= 1
        elif part[0] == "$var":
            code, name = part[3], part[4]
            if name not in best or depth < best[name][0]:
                best[name] = (depth, code)
        elif part[0] == "$enddefinitions":
            for name, (_, code) in best.items():
                ids.setdefault(code, []).append(name)
                waves[name] = []
        elif line[0] == "#":
            now = int(line[1:])
        elif line[0] in "01xzXZ" and line[1:] in ids:
            for name in ids[line[1:]]:
                waves[name].append((now, line[0].lower()))
        elif line[0] in "bB" and len(part) == 2 and part[1] in ids:
            for name in ids[part[1]]:
                waves[name].append((now, part[0][1:].lower()))
    return waves, now


def draw(waves, names, start, end, width=900):
    """Return the SVG text for the chosen signals."""
    left, row, high = 110, 46, 24
    scale = (width - left - 20) / (end - start)
    x = lambda t: left + (min(max(t, start), end) - start) * scale
    height = row * len(names) + 24
    out = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {width} {height}" '
           'font-family="Consolas,Menlo,monospace" font-size="15">',
           f'<rect width="{width}" height="{height}" rx="14" fill="#0a0830"/>']
    for k, name in enumerate(names):
        top = 22 + k * row
        base = top + high
        out.append(f'<text x="18" y="{base - 6}" fill="#d6d3ff">{escape(name)}</text>')
        events = waves[name]
        path, before = [], None
        for i, (t, v) in enumerate(events):
            t2 = events[i + 1][0] if i + 1 < len(events) else end
            if t2 <= start or t >= end or t2 == t:
                continue
            a, b = x(t), x(t2)
            if v in ("0", "1") and all(e[1] in ("0", "1", "x", "z") for e in events):
                y = top if v == "1" else base
                path.append(f"{'M' if before is None else 'L'}{a:.1f} {y}L{b:.1f} {y}")
                before = y
            else:
                bad = "x" in v or "z" in v
                label = v[0] if bad else str(int(v, 2))
                out.append(f'<rect x="{a + 1:.1f}" y="{top}" width="{max(b - a - 2, 1):.1f}" height="{high}" '
                           f'rx="5" fill="#4b44d8" fill-opacity=".45" stroke="#a9a3ff"/>')
                if b - a > 9 * len(label) + 6:
                    out.append(f'<text x="{(a + b) / 2:.1f}" y="{base - 7}" fill="#fff" '
                               f'text-anchor="middle">{label}</text>')
        if path:
            out.append(f'<path d="{"".join(path)}" fill="none" stroke="#62d3e4" stroke-width="2"/>')
    return "\n".join(out + ["</svg>"])


def main():
    p = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    p.add_argument("vcd")
    p.add_argument("signals", nargs="+")
    p.add_argument("--start", type=int, default=0, help="first time to draw, in ns")
    p.add_argument("--end", type=int, help="last time to draw, in ns")
    p.add_argument("-o", "--output", default="wave.svg")
    a = p.parse_args()
    waves, last = read_vcd(a.vcd)
    missing = [s for s in a.signals if s not in waves]
    if missing:
        p.error(f"not in the file: {', '.join(missing)}. Found: {', '.join(sorted(waves))}")
    unit = 1000                       # the testbenches use a 1 ps time precision
    end = a.end * unit if a.end else last
    Path(a.output).write_text(draw(waves, a.signals, a.start * unit, end), encoding="utf-8")
    print(f"wrote {a.output}")


if __name__ == "__main__":
    main()
