"""Draws the app logo as SVG and renders the PNGs with ImageMagick.

Run from the repository root, then `dart run flutter_launcher_icons`.
"""
import math
import subprocess

SIZE = 1024
BACKGROUND = "#17152E"
ACCENT = "#8B83FF"
BODY = "#07060F"
# (top, left, right) sticker colors, row by row
TOP = ["#FFFFFF", "#FFD60A", "#FFFFFF", "#FF3B4E", "#FFFFFF", "#2F7BFF", "#FFFFFF", "#22C55E", "#FFD60A"]
LEFT = ["#22C55E", "#22C55E", "#FF8A1F", "#FFD60A", "#22C55E", "#22C55E", "#22C55E", "#FF3B4E", "#22C55E"]
RIGHT = ["#FF3B4E", "#2F7BFF", "#FF3B4E", "#FF3B4E", "#FF3B4E", "#FFFFFF", "#FF8A1F", "#FF3B4E", "#FF3B4E"]


def point(origin, u, v, a, b):
    return (origin[0] + u[0] * a + v[0] * b, origin[1] + u[1] * a + v[1] * b)


def polygon(points, fill, stroke_width):
    text = " ".join(f"{x:.1f},{y:.1f}" for x, y in points)
    return (f'<polygon points="{text}" fill="{fill}" stroke="{fill}" '
            f'stroke-width="{stroke_width}" stroke-linejoin="round"/>')


def cube(cx, cy, edge):
    """Isometric cube centred on (cx, cy)."""
    dx, dy = edge * math.cos(math.radians(30)), edge * 0.5
    top, center = (cx, cy - edge), (cx, cy)
    upper_left, upper_right = (cx - dx, cy - dy), (cx + dx, cy - dy)
    lower_left, lower_right, bottom = (cx - dx, cy + dy), (cx + dx, cy + dy), (cx, cy + edge)
    shapes = [polygon([top, upper_right, lower_right, bottom, lower_left, upper_left], BODY, edge * 0.09)]
    faces = [
        (upper_left, (dx, -dy), (dx, dy), TOP),
        (upper_left, (dx, dy), (0, edge), LEFT),
        (center, (dx, -dy), (0, edge), RIGHT),
    ]
    cell, gap = 1 / 3, 0.04
    for origin, u, v, colors in faces:
        for i, color in enumerate(colors):
            a, b = (i % 3) * cell + gap, (i // 3) * cell + gap
            side = cell - 2 * gap
            corners = [(a, b), (a + side, b), (a + side, b + side), (a, b + side)]
            shapes.append(polygon([point(origin, u, v, *c) for c in corners], color, edge * 0.035))
    return "".join(shapes)


def brackets(half, length, radius, width):
    """Four viewfinder corners around the centre of the canvas."""
    paths = []
    for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
        x, y = SIZE / 2 + sx * half, SIZE / 2 + sy * half
        paths.append(f'<path d="M {x} {y - sy * length} L {x} {y - sy * radius} Q {x} {y} {x - sx * radius} {y} '
                     f'L {x - sx * length} {y}" fill="none" stroke="{ACCENT}" stroke-width="{width}" '
                     f'stroke-linecap="round"/>')
    return "".join(paths)


def mark(scale):
    c = SIZE / 2
    return (brackets(350 * scale, 150 * scale, 80 * scale, 44 * scale)
            + cube(c, c, 262 * scale))


def render(name, body):
    svg = f'<svg xmlns="http://www.w3.org/2000/svg" width="{SIZE}" height="{SIZE}">{body}</svg>'
    svg_path = f"assets/icon/{name}.svg"
    with open(svg_path, "w") as out:
        out.write(svg)
    png = "assets/images/logo.png" if name == "logo" else f"assets/icon/{name}.png"
    subprocess.run(["magick", "-background", "none", svg_path, "-strip", f"PNG32:{png}"], check=True)


render("logo", f'<rect width="{SIZE}" height="{SIZE}" rx="230" fill="{BACKGROUND}"/>' + mark(1.08))
# Android crops adaptive icons to a circle, so the mark stays inside the safe zone
render("foreground", mark(0.72))
