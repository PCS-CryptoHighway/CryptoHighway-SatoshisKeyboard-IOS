#!/usr/bin/env python3
"""
B6 — Bushidō forge-tier görsel merdiveni jeneratörü.

Base pixel-art SVG'lerden (Assets.xcassets) 3 tier varyantı üretir:
  paragon  : çelik köşe çentikleri (ustalık işareti, sade)
  ancient  : + fildişi fırça izleri (köşegen, iki köşe)
  primal   : + altın halo pikselleri + altın çentikler (NİRVANA — satın alınmaz,
             yalnız forge ile kazanılır)

Kanon dili: süslemeler HER item'da aynı gramerle biner (külliyat tutarlılığı,
Mekanizma Kanunu #3). Base ikonun kimliği asla örtülmez — süsleme kenar
bölgesinde kalır (4px grid, 96×96).
"""

import json
import os
import re

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ITEMS_DIR = os.path.join(REPO, "CryptoHighway/Assets.xcassets/Images/items")

BASES = [
    "item-bushido-zanshin-blade",
    "item-bushido-enso-brush",
    "item-bushido-mushin-keys",
    "item-bushido-fudo-ember",
    "item-bushido-ikken-taiko",
    # TEMPEST hattı — merdiven dili KANON (çelik/fildişi/altın her hatta aynı;
    # kazanılan dil satın alınan kimlikten bağımsız tek gramerdir).
    "item-tempest-raiko-fang",
    "item-tempest-arashi-keys",
    "item-tempest-kaminari-drum",
    "item-tempest-denko-coil",
    "item-tempest-susanoo-banner",
    # TETSU hattı — KURAL #1 (IT IS GOING TO HURT MORE); merdiven dili kanon.
    "item-tetsu-anvil",
    "item-tetsu-hammer",
    "item-tetsu-chain",
    "item-tetsu-brand",
    "item-tetsu-core",
]

STEEL = "#8A8F98"
IVORY = "#E8E0CD"
GOLD = "#D9A441"

def rects(color, coords):
    inner = "".join(f'<rect x="{x}" y="{y}" width="{w}" height="{h}"/>' for x, y, w, h in coords)
    return f'<g fill="{color}">{inner}</g>'

# Köşe çentikleri (L biçimi, 4 köşe) — kenardan 4px içeride.
CORNER_TICKS = [
    (4, 4, 8, 4), (4, 4, 4, 8),
    (84, 4, 8, 4), (88, 4, 4, 8),
    (4, 88, 8, 4), (4, 84, 4, 8),
    (84, 88, 8, 4), (88, 84, 4, 8),
]

# Fırça izleri — sol-üst ve sağ-alt köşegen kısa darbeler.
BRUSH_STROKES = [
    (12, 16, 4, 4), (16, 12, 4, 4), (20, 8, 4, 4),
    (72, 84, 4, 4), (76, 80, 4, 4), (80, 76, 4, 4),
]

# Altın halo — kenar ortalarında nefes alan piksel çiftleri.
GOLD_HALO = [
    (44, 0, 8, 4), (44, 92, 8, 4),
    (0, 44, 4, 8), (92, 44, 4, 8),
    (16, 4, 4, 4), (76, 4, 4, 4),
    (16, 88, 4, 4), (76, 88, 4, 4),
]

TIERS = {
    "paragon": [rects(STEEL, CORNER_TICKS)],
    "ancient": [rects(STEEL, CORNER_TICKS), rects(IVORY, BRUSH_STROKES)],
    "primal": [rects(GOLD, CORNER_TICKS), rects(IVORY, BRUSH_STROKES), rects(GOLD, GOLD_HALO)],
}

def contents_json(filename):
    return {
        "images": [{"filename": filename, "idiom": "universal"}],
        "info": {"author": "xcode", "version": 1},
        "properties": {"preserves-vector-representation": True},
    }

def main():
    made = 0
    for base in BASES:
        src = os.path.join(ITEMS_DIR, f"{base}.imageset/{base}.svg")
        svg = open(src).read()
        for tier, overlays in TIERS.items():
            name = f"{base}-{tier}"
            out_dir = os.path.join(ITEMS_DIR, f"{name}.imageset")
            os.makedirs(out_dir, exist_ok=True)
            overlay_markup = "".join(overlays)
            variant = re.sub(r"</svg>\s*$", overlay_markup + "</svg>", svg)
            open(os.path.join(out_dir, f"{name}.svg"), "w").write(variant)
            json.dump(contents_json(f"{name}.svg"), open(os.path.join(out_dir, "Contents.json"), "w"), indent=2)
            made += 1
            print("yazıldı:", name)
    print(f"Toplam {made} varyant.")

if __name__ == "__main__":
    main()
