"""Build the Wuduh Omani rial sign font from official CBO SVG artwork.

The generated font maps the approved future Unicode code point U+20C4
(OMANI RIAL SIGN) to CBO's exact light, medium, and bold outlines.

Requires: pip install fonttools
"""

from __future__ import annotations

import sys
import xml.etree.ElementTree as ET
from pathlib import Path

from fontTools.fontBuilder import FontBuilder
from fontTools.pens.cu2quPen import Cu2QuPen
from fontTools.pens.transformPen import TransformPen
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.svgLib.path import parse_path


ROOT = Path(__file__).resolve().parents[1]
SOURCE_DIR = ROOT / "assets" / "fonts" / "source"
OUTPUT_DIR = ROOT / "assets" / "fonts"
UNICODE_CODEPOINT = 0x20C4
UNITS_PER_EM = 1000
GLYPH_HEIGHT = 700
LEFT_BEARING = 45
RIGHT_BEARING = 75

WEIGHTS = {
    "Light": (300, SOURCE_DIR / "omani_rial_light.svg"),
    "Medium": (500, SOURCE_DIR / "omani_rial_medium.svg"),
    "Bold": (700, SOURCE_DIR / "omani_rial_bold.svg"),
}


def read_svg(svg_path: Path) -> tuple[float, float, list[str]]:
    root = ET.parse(svg_path).getroot()
    view_box = root.attrib["viewBox"].split()
    width = float(view_box[2])
    height = float(view_box[3])
    paths = [
        element.attrib["d"]
        for element in root.iter()
        if element.tag.rsplit("}", 1)[-1] == "path"
    ]
    if not paths:
        raise ValueError(f"No vector path found in {svg_path}")
    return width, height, paths


def build_glyph(svg_path: Path):
    width, height, paths = read_svg(svg_path)
    scale = GLYPH_HEIGHT / height
    glyph_width = round(width * scale)

    glyph_pen = TTGlyphPen(None)
    quadratic_pen = Cu2QuPen(glyph_pen, max_err=1.0, reverse_direction=False)
    transform_pen = TransformPen(
        quadratic_pen,
        (scale, 0, 0, -scale, LEFT_BEARING, GLYPH_HEIGHT),
    )
    for path_data in paths:
        parse_path(path_data, transform_pen)

    advance = LEFT_BEARING + glyph_width + RIGHT_BEARING
    return glyph_pen.glyph(), advance


def build_font(style_name: str, weight: int, svg_path: Path) -> Path:
    glyph, advance = build_glyph(svg_path)
    empty_pen = TTGlyphPen(None)
    family_name = "Wuduh Omani Rial"
    compact_style = style_name.replace(" ", "")

    builder = FontBuilder(UNITS_PER_EM, isTTF=True)
    builder.setupGlyphOrder([".notdef", "omaniRial"])
    builder.setupCharacterMap({UNICODE_CODEPOINT: "omaniRial"})
    builder.setupGlyf({".notdef": empty_pen.glyph(), "omaniRial": glyph})
    builder.setupHorizontalMetrics(
        {
            ".notdef": (600, 0),
            "omaniRial": (advance, LEFT_BEARING),
        }
    )
    builder.setupHorizontalHeader(ascent=800, descent=-200)
    builder.setupNameTable(
        {
            "familyName": family_name,
            "styleName": style_name,
            "uniqueFontIdentifier": f"WuduhOmaniRial-{compact_style}-1.000",
            "fullName": f"{family_name} {style_name}",
            "psName": f"WuduhOmaniRial-{compact_style}",
            "version": "Version 1.000",
        }
    )
    builder.setupOS2(
        sTypoAscender=800,
        sTypoDescender=-200,
        usWinAscent=800,
        usWinDescent=200,
        sCapHeight=700,
        sxHeight=500,
        usWeightClass=weight,
        usWidthClass=5,
    )
    builder.setupPost()
    builder.setupMaxp()

    output = OUTPUT_DIR / f"OmaniRialSign-{style_name}.ttf"
    builder.save(output)
    return output


def main() -> int:
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    outputs = [
        build_font(style, weight, svg_path)
        for style, (weight, svg_path) in WEIGHTS.items()
    ]
    for output in outputs:
        print(output.relative_to(ROOT))
    return 0


if __name__ == "__main__":
    sys.exit(main())
