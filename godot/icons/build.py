#!/usr/bin/env python3
"""Build every GIGAWATT icon from one geometry: python3 godot/icons/build.py
Needs: pip install cairosvg pillow. Writes the SVGs next to this file and the
PNG/ICO files Godot, scripts/package.sh and the site read."""
import io
from pathlib import Path

import cairosvg
from PIL import Image

HERE = Path(__file__).resolve().parent
BRAND = HERE.parent / "assets" / "brand"
SITE = HERE.parent.parent / "site" / "assets"

BONE, INK, ORANGE = "#ece6da", "#14120f", "#ff7a1a"
DEFS = f"""<defs>
<linearGradient id="bone" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#f6f1e6"/><stop offset=".55" stop-color="#d9d2c4"/><stop offset="1" stop-color="#8f897e"/></linearGradient>
<linearGradient id="fire" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffc24a"/><stop offset=".45" stop-color="{ORANGE}"/><stop offset="1" stop-color="#e2470a"/></linearGradient>
<radialGradient id="bg" cx=".5" cy=".42" r=".75"><stop offset="0" stop-color="#241c15"/><stop offset=".6" stop-color="#0c0a08"/><stop offset="1" stop-color="#000"/></radialGradient>
<radialGradient id="glow" cx=".5" cy=".5" r=".5"><stop offset="0" stop-color="{ORANGE}" stop-opacity=".55"/><stop offset="1" stop-color="{ORANGE}" stop-opacity="0"/></radialGradient>
<linearGradient id="rim" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#7a7367"/><stop offset="1" stop-color="#2a2621"/></linearGradient>
</defs>"""
# All geometry is on a 1024 grid, motif centred on (512, 512).
BOLT = "M622 112 318 566H488L402 912 712 446H540Z"
SLABS = [206 + 162 * i for i in range(4)]  # four rack units, 126 tall, 36 apart
GLOW = '<circle cx="512" cy="512" r="440" fill="url(#glow)"/>'
TILE = ('<rect x="32" y="32" width="960" height="960" rx="216" fill="url(#bg)"/>'
        '<rect x="38" y="38" width="948" height="948" rx="210" fill="none" stroke="url(#rim)" stroke-width="12"/>')


def rack(fill, detail=True, led=ORANGE, dark=INK):
    s = ""
    for y in SLABS:
        s += f'<rect x="262" y="{y}" width="500" height="126" rx="18" fill="{fill}"/>'
        if detail:
            s += (f'<circle cx="312" cy="{y + 63}" r="17" fill="{led}"/><circle cx="364" cy="{y + 63}" r="17" fill="{dark}"/>'
                  f'<rect x="596" y="{y + 38}" width="118" height="14" rx="7" fill="{dark}"/>'
                  f'<rect x="596" y="{y + 74}" width="118" height="14" rx="7" fill="{dark}"/>')
    return s


def bolt(fill, gap="#0a0806", width=68):
    return (f'<path d="{BOLT}" fill="{gap}" stroke="{gap}" stroke-width="{width}" stroke-linejoin="round"/>'
            f'<path d="{BOLT}" fill="{fill}"/>')


def motif():
    return rack("url(#bone)") + bolt("url(#fire)")


def mono():
    """White-on-black luminance art; main() turns luminance into alpha (Android themed icons read alpha only)."""
    return ('<rect width="1024" height="1024" fill="#000"/>' + rack("#fff", led="#000", dark="#000")
            + bolt("#fff", gap="#000"))


def svg(body, size=1024, defs=True):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {size} {size}" width="{size}" height="{size}">'
            f'{DEFS if defs else ""}{body}</svg>\n')


def scaled(body, k, size=1024):
    """Scale a 1024-grid body by k about its centre and recentre it on a size x size canvas."""
    c = size / 2
    return f'<g transform="translate({c} {c}) scale({k}) translate(-512 -512)">{body}</g>'


# Adaptive layers are 432 px; launchers only guarantee the central 66% (a 285 px circle).
# The motif's farthest point (bolt tip + gap stroke) is 435 grid units from centre; it is fitted
# to 58% so the bolt tips keep clear air inside a circular mask.
SAFE = 0.58 * 432 / 2 / 435
FILES = {
    "icon.svg": svg(TILE + GLOW + motif()),
    "adaptive_foreground.svg": svg(scaled(motif(), SAFE, 432), 432),
    "adaptive_background.svg": svg('<rect width="432" height="432" fill="url(#bg)"/>' + scaled(GLOW, SAFE * 1.25, 432), 432),
    "adaptive_monochrome.svg": svg('<rect width="432" height="432" fill="#000"/>' + scaled(mono(), SAFE, 432), 432, defs=False),
    # iOS wants a full-bleed opaque square; the OS rounds the corners.
    "ios.svg": svg('<rect width="1024" height="1024" fill="url(#bg)"/>' + GLOW + scaled(motif(), 0.92)),
}


def png(name, size):
    data = cairosvg.svg2png(bytestring=FILES[name].encode(), output_width=size, output_height=size)
    return Image.open(io.BytesIO(data)).convert("RGBA")


def main():
    for name, text in FILES.items():
        (HERE / name).write_text(text)
    master = png("icon.svg", 1024)
    master.save(BRAND / "icon.png", optimize=True)
    # Small sizes are rendered from the vector, not downsampled, so edges stay crisp.
    ico = [png("icon.svg", s) for s in (256, 128, 64, 48, 32, 16)]
    ico[0].save(BRAND / "icon.ico", format="ICO", append_images=ico[1:], sizes=[(i.width, i.height) for i in ico])
    png("icon.svg", 192).save(HERE / "android" / "main_192x192.png", optimize=True)
    for layer in ("foreground", "background"):
        png(f"adaptive_{layer}.svg", 432).save(HERE / "android" / f"adaptive_{layer}_432x432.png", optimize=True)
    white = Image.new("RGBA", (432, 432), "#fff")
    white.putalpha(png("adaptive_monochrome.svg", 432).convert("L"))
    white.save(HERE / "android" / "adaptive_monochrome_432x432.png", optimize=True)
    png("ios.svg", 1024).convert("RGB").save(HERE / "ios" / "icon_1024x1024.png", optimize=True)
    # Favicon: flat colours, no detail, so it survives 16 px.
    fav = ('<rect width="1024" height="1024" rx="216" fill="#0c0a08"/>'
           + scaled(rack(BONE, detail=False) + bolt(ORANGE, gap="#0c0a08", width=84), 1.08))
    (SITE / "favicon.svg").write_text(svg(fav, defs=False))


if __name__ == "__main__":
    main()
