#!/usr/bin/env python3
"""Builds every Friends Laundry icon from one design.

    python3 branding/build_icons.py      # needs rsvg-convert (brew install librsvg)
"""
import math
import pathlib
import subprocess

ROOT = pathlib.Path(__file__).resolve().parent.parent
RES = ROOT / "android/app/src/main/res"
C = 512  # centre


def spiral(cx, cy, a, b, t0, t1, phase, steps=140):
    pts = []
    for i in range(steps + 1):
        t = t0 + (t1 - t0) * i / steps
        r = a + b * t
        pts.append((cx + r * math.cos(t + phase), cy + r * math.sin(t + phase)))
    return "M" + " L".join(f"{x:.1f} {y:.1f}" for x, y in pts)


def swirl():
    cx, cy = 492, 500
    arms = [
        ("#FFFFFF", 30, 0.0), ("#9FD3FF", 26, math.pi * .5),
        ("#5FB4FF", 24, math.pi), ("#D6ECFF", 22, math.pi * 1.5),
    ]
    out = []
    for col, w, ph in arms:
        d = spiral(cx, cy, 6, 21, 0.4, 3.1 * math.pi, ph)
        out.append(f'<path d="{d}" fill="none" stroke="{col}" stroke-width="{w}" '
                   f'stroke-linecap="round" opacity=".95"/>')
    # green rinse wave sweeping the right side
    out.append('<path d="M560 286 C700 330 742 520 650 650 C610 705 545 735 480 738" '
               'fill="none" stroke="url(#green)" stroke-width="46" stroke-linecap="round"/>')
    out.append('<path d="M600 312 C690 370 706 500 650 590" fill="none" '
               'stroke="#E9FBD9" stroke-width="12" stroke-linecap="round" opacity=".8"/>')
    return "".join(out)


DEFS = """<defs>
  <linearGradient id="bg" x1="0" y1="0" x2="1" y2="1">
    <stop offset="0" stop-color="#4A1FB0"/><stop offset="1" stop-color="#8240E6"/></linearGradient>
  <linearGradient id="ring" x1="0" y1="0" x2="1" y2="1">
    <stop offset="0" stop-color="#FFFFFF"/><stop offset="1" stop-color="#DCDFEA"/></linearGradient>
  <radialGradient id="drum" cx="40%" cy="35%" r="75%">
    <stop offset="0" stop-color="#3B8CFF"/><stop offset="1" stop-color="#1747C9"/></radialGradient>
  <linearGradient id="green" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0" stop-color="#A6E85A"/><stop offset="1" stop-color="#2FC28B"/></linearGradient>
  <filter id="sh" x="-30%" y="-30%" width="160%" height="160%">
    <feDropShadow dx="0" dy="18" stdDeviation="22" flood-color="#1A0650" flood-opacity=".45"/></filter>
  <clipPath id="disc"><circle cx="512" cy="512" r="236"/></clipPath>
</defs>"""

BG = '<rect width="1024" height="1024" fill="url(#bg)"/>' \
     '<circle cx="300" cy="200" r="420" fill="#FFFFFF" opacity=".06"/>'

MARK = f"""
<circle cx="{C}" cy="{C}" r="300" fill="url(#ring)" filter="url(#sh)"/>
<circle cx="{C}" cy="{C}" r="252" fill="#C9CEDD"/>
<circle cx="{C}" cy="{C}" r="242" fill="#163E9E"/>
<circle cx="{C}" cy="{C}" r="236" fill="url(#drum)"/>
<g clip-path="url(#disc)">{swirl()}</g>
<path d="M330 400 A200 200 0 0 1 440 300" fill="none" stroke="#FFFFFF" stroke-width="14" stroke-linecap="round" opacity=".35"/>
"""

MONO = f"""
<circle cx="{C}" cy="{C}" r="300" fill="none" stroke="#fff" stroke-width="46"/>
<g clip-path="url(#disc)"><path d="{spiral(492, 500, 6, 21, .4, 3.1 * math.pi, 0)}" fill="none" stroke="#fff" stroke-width="34" stroke-linecap="round"/>
<path d="M560 286 C700 330 742 520 650 650 C610 705 545 735 480 738" fill="none" stroke="#fff" stroke-width="46" stroke-linecap="round"/></g>
"""


def svg(body):
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">{DEFS}{body}</svg>'


def scaled(body, k):
    return f'<g transform="translate(512 512) scale({k}) translate(-512 -512)">{body}</g>'


def clip(body, shape):
    return f'<clipPath id="s">{shape}</clipPath><g clip-path="url(#s)">{body}</g>'


def render(text, path, size):
    path.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run(["rsvg-convert", "-w", str(size), "-h", str(size), "-o", str(path)],
                   input=text.encode(), check=True)


def main():
    full = svg(BG + MARK)
    (ROOT / "branding/friends-laundry-icon.svg").write_text(full)
    render(full, ROOT / "branding/friends-laundry-icon.png", 1024)
    render(full, ROOT / "branding/play-icon-512.png", 512)
    render(svg(BG + scaled(MARK, .9)), ROOT / "assets/brand/logo.png", 384)
    legacy = svg(clip(BG + scaled(MARK, .95), '<rect x="40" y="40" width="944" height="944" rx="220"/>'))
    rnd = svg(clip(BG + scaled(MARK, .95), '<circle cx="512" cy="512" r="472"/>'))
    for dpi, s in {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}.items():
        d = RES / f"mipmap-{dpi}"
        render(legacy, d / "ic_launcher.png", round(48 * s))
        render(rnd, d / "ic_launcher_round.png", round(48 * s))
        render(svg(BG), d / "ic_launcher_background.png", round(108 * s))
        render(svg(scaled(MARK, .74)), d / "ic_launcher_foreground.png", round(108 * s))
        render(svg(scaled(MONO, .74)), d / "ic_launcher_monochrome.png", round(108 * s))
    print("icons written")


if __name__ == "__main__":
    main()
