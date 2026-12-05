#!/usr/bin/env python3
"""Generate light + dark yazi flavors from a Catppuccin Latte theme.toml.

Usage: python3 recolor_yazi.py ~/.config/yazi/theme.toml

Writes (next to the input file):
  flavors/milktea-light.yazi/flavor.toml
  flavors/milktea-dark.yazi/flavor.toml
Your original file is left untouched; replace its contents with the
[flavor] block printed at the end.
"""
import os
import re
import sys

# Single pastel accent set (same in both modes)
STRAWBERRY, ORANGE, LEMON = "#cf8282", "#d4a266", "#e3cd7f"
LEAF, MINT, SKY = "#9ccc96", "#99cfac", "#90cdde"
BLUEBERRY, GRAPE, LILAC, PINK = "#9bb0de", "#9b98d6", "#dbb4d3", "#edb7ca"

# Neutrals: dark is the light set reversed
LIGHT = dict(foam="#f8f4e9", cream="#f0e8da", base="#e6d9c8", tea="#decec1",
             sub2="#6b564b", sub1="#4f453f", text="#403732", hi="#383029")
DARK = dict(foam="#383029", cream="#403732", base="#4f453f", tea="#6b564b",
            sub2="#decec1", sub1="#e6d9c8", text="#f0e8da", hi="#f8f4e9")

ACCENTS = {
    "#d20f39": STRAWBERRY, "#e64553": STRAWBERRY, "#dd7878": STRAWBERRY,
    "#fe640b": ORANGE, "#dc8a78": ORANGE,
    "#df8e1d": LEMON, "#40a02b": LEAF, "#179299": MINT,
    "#209fb5": SKY, "#04a5e5": SKY, "#1e66f5": BLUEBERRY,
    "#8839ef": GRAPE, "#babbf1": GRAPE, "#ea76cb": LILAC, "#e6bccb": PINK,
}


def tables(n):
    common = {
        **ACCENTS,
        "#eff1f5": n["foam"], "#ffffff": n["foam"],
        "#e6e9ef": n["cream"], "#dce0e8": n["cream"],
        "#ccd0da": n["base"], "#bcc0cc": n["base"],
        "#acb0be": n["tea"],
        "#999999": n["sub2"], "#8c8fa1": n["sub2"], "#7c7f93": n["sub2"],
        "#6c6f85": n["sub1"], "#5c5f77": n["sub1"],
    }
    # Icons are text drawn straight on the terminal background, so pale
    # "surface" colors must become readable foregrounds instead.
    icon = {**common,
            "#eff1f5": n["sub1"],
            "#e6e9ef": n["sub2"], "#dce0e8": n["sub2"],
            "#ccd0da": n["sub2"], "#bcc0cc": n["sub2"]}
    return common, icon


HEX = re.compile(r"#[0-9a-fA-F]{6}")


def convert(text, table):
    return HEX.sub(lambda m: table.get(m.group(0).lower(), m.group(0)), text)


def build(src, n):
    common, icon = tables(n)
    head, sep, rest = src.partition("[icon]")
    # Flavors take previews from tmtheme.xml, not syntect_theme
    head = re.sub(r"^syntect_theme\s*=.*\n", "", head, flags=re.M)
    return convert(head, common) + sep + convert(rest, icon)


def main(path):
    with open(path, encoding="utf-8") as f:
        src = f.read()
    base = os.path.dirname(os.path.abspath(path))
    for name, n in (("light", LIGHT), ("dark", DARK)):
        d = os.path.join(base, "flavors", f"milktea-{name}.yazi")
        os.makedirs(d, exist_ok=True)
        with open(os.path.join(d, "flavor.toml"), "w", encoding="utf-8") as f:
            f.write(build(src, n))
        print("wrote", d)
    print('\nPut this in theme.toml:\n\n[flavor]\ndark  = "milktea-dark"\nlight = "milktea-light"')


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    main(sys.argv[1])
