#!/usr/bin/env python3
"""Generate sample images in various formats for benou examples.

Requires: pip install Pillow fpdf2
"""

from pathlib import Path
from PIL import Image, ImageDraw

OUT = Path(__file__).parent


def make_gradient_photo(width=640, height=480):
    img = Image.new("RGB", (width, height))
    pixels = img.load()
    for y in range(height):
        for x in range(width):
            r = int(255 * x / width)
            g = int(255 * y / height)
            b = int(255 * (1 - x / width))
            pixels[x, y] = (r, g, b)

    draw = ImageDraw.Draw(img)
    draw.ellipse(
        [width // 4, height // 4, 3 * width // 4, 3 * height // 4],
        outline="white",
        width=3,
    )
    draw.rectangle(
        [width // 6, height // 3, width // 3, 2 * height // 3],
        outline="white",
        width=2,
    )
    draw.text((width // 2 - 50, height - 40), "Sample Photo", fill="white")
    return img


def make_svg_chart():
    bars = [("Q1", 35), ("Q2", 52), ("Q3", 48), ("Q4", 71)]
    w, h = 400, 250
    margin = 50
    bar_w = 50
    max_val = 80
    spacing = (w - 2 * margin) / len(bars)

    svg = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}">']
    svg.append(f'  <rect width="{w}" height="{h}" fill="white"/>')
    svg.append(
        f'  <line x1="{margin}" y1="{h - margin}" x2="{w - margin}" '
        f'y2="{h - margin}" stroke="#333" stroke-width="1.5"/>'
    )
    svg.append(
        f'  <line x1="{margin}" y1="{margin}" x2="{margin}" '
        f'y2="{h - margin}" stroke="#333" stroke-width="1.5"/>'
    )

    colors = ["#2C5AA0", "#3A7BD5", "#5B9BD5", "#1a5276"]
    for i, (label, val) in enumerate(bars):
        x = margin + i * spacing + (spacing - bar_w) / 2
        bar_h = (val / max_val) * (h - 2 * margin)
        y = h - margin - bar_h
        svg.append(
            f'  <rect x="{x}" y="{y}" width="{bar_w}" height="{bar_h}" '
            f'fill="{colors[i]}" rx="3"/>'
        )
        svg.append(
            f'  <text x="{x + bar_w / 2}" y="{h - margin + 18}" '
            f'text-anchor="middle" font-size="12" fill="#333">{label}</text>'
        )
        svg.append(
            f'  <text x="{x + bar_w / 2}" y="{y - 5}" '
            f'text-anchor="middle" font-size="11" fill="#333">{val}%</text>'
        )

    svg.append(
        f'  <text x="{w / 2}" y="20" text-anchor="middle" '
        f'font-size="14" font-weight="bold" fill="#333">Quarterly Performance</text>'
    )
    svg.append("</svg>")
    return "\n".join(svg)


def make_pdf_diagram():
    from fpdf import FPDF

    pdf = FPDF(unit="pt", format=(300, 200))
    pdf.add_page()
    pdf.set_font("Helvetica", size=10)

    boxes = [
        (30, 80, 70, 35, "Input"),
        (120, 80, 70, 35, "Process"),
        (210, 80, 70, 35, "Output"),
    ]
    pdf.set_draw_color(44, 90, 160)
    pdf.set_fill_color(235, 241, 250)
    for x, y, bw, bh, label in boxes:
        pdf.rect(x, y, bw, bh, style="DF")
        pdf.set_xy(x, y + bh / 2 - 5)
        pdf.cell(bw, 10, label, align="C")

    pdf.set_draw_color(100, 100, 100)
    for i in range(len(boxes) - 1):
        x1 = boxes[i][0] + boxes[i][2]
        x2 = boxes[i + 1][0]
        y = boxes[i][1] + boxes[i][3] / 2
        pdf.line(x1, y, x2, y)
        pdf.line(x2, y, x2 - 6, y - 4)
        pdf.line(x2, y, x2 - 6, y + 4)

    pdf.set_xy(0, 20)
    pdf.set_font("Helvetica", "B", 12)
    pdf.cell(300, 10, "System Diagram", align="C")

    pdf.output(str(OUT / "sample-diagram.pdf"))
    print("  Created sample-diagram.pdf")


if __name__ == "__main__":
    print("Generating sample assets...")

    photo = make_gradient_photo()
    photo.save(OUT / "sample-photo.png")
    print("  Created sample-photo.png")

    photo.save(OUT / "sample-photo.jpg", quality=85)
    print("  Created sample-photo.jpg")

    photo.save(OUT / "sample-photo.tiff")
    print("  Created sample-photo.tiff (Note: Typst cannot render TIFF)")

    (OUT / "sample-chart.svg").write_text(make_svg_chart())
    print("  Created sample-chart.svg")

    make_pdf_diagram()

    print("\nDone! Typst supports: PNG, JPG, SVG, PDF. NOT: TIFF.")
