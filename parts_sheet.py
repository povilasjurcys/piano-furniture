#!/usr/bin/env python3
"""
Generate a 2D cut-sheet (HTML + inline SVG) from piano.scad.

The part dimensions live in piano.scad (the `parts` list), so this script never
duplicates them: it runs OpenSCAD with -D emit_parts=true, reads the echoed
PART| records, and draws each panel to scale with its dimensions, quantity,
notes, and any through-cutouts.

Usage:
    python3 parts_sheet.py                 # -> parts.html, then open it
    python3 parts_sheet.py --scad foo.scad --out foo.html
"""
import argparse
import re
import shutil
import subprocess
import sys
from pathlib import Path

PART_RE = re.compile(r'ECHO:\s*"(PART\|.*)"\s*$')


def find_openscad():
    for cand in ("openscad", "/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD"):
        p = shutil.which(cand) or (cand if Path(cand).exists() else None)
        if p:
            return p
    sys.exit("error: openscad not found on PATH")


def run_openscad(scad, openscad):
    """Run OpenSCAD with emit_parts=true and return the raw echo lines."""
    echo_path = Path(scad).with_suffix(".echo")
    subprocess.run(
        [openscad, "-D", "emit_parts=true", "-o", str(echo_path), scad],
        check=True, capture_output=True, text=True,
    )
    lines = echo_path.read_text().splitlines()
    echo_path.unlink(missing_ok=True)
    return lines


def parse_parts(lines):
    parts = []
    for line in lines:
        m = PART_RE.search(line)
        if not m:
            continue
        f = m.group(1).split("|")
        # PART | name | qty | w | h | thick | notes | notches
        name, qty, w, h, thick, notes, notches = f[1], f[2], f[3], f[4], f[5], f[6], f[7]
        cutouts = []
        for n in filter(None, notches.split(";")):
            x, y, cw, ch = (float(v) for v in n.split(","))
            cutouts.append((x, y, cw, ch))
        parts.append(dict(
            name=name, qty=int(qty),
            w=float(w), h=float(h), thick=float(thick),
            notes=notes, cutouts=cutouts,
        ))
    return parts


# ---- SVG drawing -----------------------------------------------------------
PAD = 46          # px padding around the panel inside the SVG (room for dims)
MAX_DRAW = 320    # px: longest side of any panel is scaled to this


def svg_for(part):
    w, h = part["w"], part["h"]
    scale = MAX_DRAW / max(w, h)
    pw, ph = w * scale, h * scale
    W, H = pw + 2 * PAD, ph + 2 * PAD
    # panel-local (origin bottom-left) -> svg (origin top-left)
    def X(x): return PAD + x * scale
    def Y(y): return PAD + ph - y * scale

    e = []
    e.append(f'<svg viewBox="0 0 {W:.0f} {H:.0f}" preserveAspectRatio="xMidYMid meet">')
    # panel
    e.append(f'<rect x="{PAD}" y="{PAD}" width="{pw:.1f}" height="{ph:.1f}" '
             f'class="panel"/>')
    # cutouts
    for (cx, cy, cw, ch) in part["cutouts"]:
        e.append(f'<rect x="{X(cx):.1f}" y="{Y(cy + ch):.1f}" '
                 f'width="{cw * scale:.1f}" height="{ch * scale:.1f}" class="cut"/>')
        e.append(f'<text x="{X(cx + cw / 2):.1f}" y="{Y(cy + ch) - 4:.1f}" '
                 f'class="dim cutdim">{cw:g}×{ch:g}</text>')
    # width dimension (top)
    yT = PAD - 14
    e.append(f'<line x1="{PAD}" y1="{yT}" x2="{PAD + pw:.1f}" y2="{yT}" class="dimline"/>')
    e.append(f'<line x1="{PAD}" y1="{yT - 4}" x2="{PAD}" y2="{yT + 4}" class="dimline"/>')
    e.append(f'<line x1="{PAD + pw:.1f}" y1="{yT - 4}" x2="{PAD + pw:.1f}" y2="{yT + 4}" class="dimline"/>')
    e.append(f'<text x="{PAD + pw / 2:.1f}" y="{yT - 5}" class="dim">{w:g}</text>')
    # height dimension (left, rotated)
    xL = PAD - 14
    e.append(f'<line x1="{xL}" y1="{PAD}" x2="{xL}" y2="{PAD + ph:.1f}" class="dimline"/>')
    e.append(f'<line x1="{xL - 4}" y1="{PAD}" x2="{xL + 4}" y2="{PAD}" class="dimline"/>')
    e.append(f'<line x1="{xL - 4}" y1="{PAD + ph:.1f}" x2="{xL + 4}" y2="{PAD + ph:.1f}" class="dimline"/>')
    e.append(f'<text x="{xL - 5}" y="{PAD + ph / 2:.1f}" class="dim" '
             f'transform="rotate(-90 {xL - 5} {PAD + ph / 2:.1f})">{h:g}</text>')
    e.append("</svg>")
    return "\n".join(e)


def card(part):
    qty = f'<span class="qty">×{part["qty"]}</span>' if part["qty"] > 1 else ""
    notes = f'<div class="notes">{part["notes"]}</div>' if part["notes"] else ""
    return f"""<div class="card">
  <div class="head"><span class="name">{part['name']}</span>{qty}</div>
  {svg_for(part)}
  <div class="meta">{part['w']:g} × {part['h']:g} × {part['thick']:g} mm</div>
  {notes}
</div>"""


def build_html(parts, scad):
    total_panels = sum(p["qty"] for p in parts)
    cards = "\n".join(card(p) for p in parts)
    return f"""<!doctype html>
<html lang="en"><head><meta charset="utf-8">
<title>Parts cut sheet — {Path(scad).name}</title>
<style>
  :root {{ color-scheme: light; }}
  body {{ font: 14px/1.4 -apple-system, system-ui, sans-serif; margin: 0; padding: 24px;
         background: #f6f5f2; color: #222; }}
  h1 {{ font-size: 20px; margin: 0 0 2px; }}
  .sub {{ color: #777; margin: 0 0 20px; font-size: 13px; }}
  .grid {{ display: grid; grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
           gap: 18px; }}
  .card {{ background: #fff; border: 1px solid #e3e0d8; border-radius: 10px;
           padding: 14px; display: flex; flex-direction: column; }}
  .head {{ display: flex; justify-content: space-between; align-items: baseline;
           margin-bottom: 6px; }}
  .name {{ font-weight: 600; }}
  .qty {{ background: #8a5a2b; color: #fff; font-weight: 600; font-size: 12px;
          padding: 1px 8px; border-radius: 20px; }}
  svg {{ width: 100%; height: auto; display: block; }}
  .panel {{ fill: #f0e3cf; stroke: #8a5a2b; stroke-width: 1.5; }}
  .cut {{ fill: #f6f5f2; stroke: #b04a3a; stroke-width: 1.2; stroke-dasharray: 4 3; }}
  .dim {{ font-size: 12px; fill: #444; text-anchor: middle; dominant-baseline: ideographic; }}
  .cutdim {{ font-size: 10px; fill: #b04a3a; }}
  .dimline {{ stroke: #999; stroke-width: 1; }}
  .meta {{ margin-top: 8px; font-variant-numeric: tabular-nums; color: #333; }}
  .notes {{ color: #888; font-size: 12px; font-style: italic; margin-top: 2px; }}
  @media print {{ body {{ background: #fff; }} .card {{ break-inside: avoid; }} }}
</style></head>
<body>
<h1>Parts cut sheet</h1>
<p class="sub">{len(parts)} distinct parts — {total_panels} panels total ·
   generated from {Path(scad).name} · all dimensions in mm ·
   <span style="color:#b04a3a">red dashed</span> = through-cutout</p>
<div class="grid">
{cards}
</div>
</body></html>"""


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--scad", default="piano.scad")
    ap.add_argument("--out", default="parts.html")
    args = ap.parse_args()

    openscad = find_openscad()
    parts = parse_parts(run_openscad(args.scad, openscad))
    if not parts:
        sys.exit("error: no PART| records found — is the parts schedule in the .scad?")
    Path(args.out).write_text(build_html(parts, args.scad))
    print(f"wrote {args.out}  ({len(parts)} parts, "
          f"{sum(p['qty'] for p in parts)} panels)")


if __name__ == "__main__":
    main()
