"""Draws the placeholder tiles for Uncle Ian's house into assets/tiles/house_tiles.png.
Run from the project folder:  python tools/draw_house_tiles.py
The tiles are 16x16 and sit in one row, left to right (atlas x = 0, 1, 2 ...):
  0 floor       wooden floorboards
  1 floor_worn  floorboards with a stain and a crack
  2 wall        the front of a wall (old wallpaper, skirting board at the bottom)
  3 wall_top    the top of a wall, seen from above (solid)
  4 doormat     a scruffy mat by the front door
"""
from pathlib import Path
from PIL import Image

OUT = Path("assets/tiles/house_tiles.png")

COLORS = {
    "k": (26, 20, 32, 255),      # darkest outline (#1A1420 panel colour)
    "w": (122, 84, 58, 255),     # wood
    "W": (96, 64, 44, 255),      # wood shadow / board gaps
    "l": (146, 104, 72, 255),    # wood highlight
    "x": (70, 50, 40, 255),      # stain
    "p": (110, 92, 120, 255),    # wallpaper
    "P": (88, 72, 98, 255),      # wallpaper stripe
    "q": (140, 124, 140, 255),   # peeling paper
    "s": (64, 46, 36, 255),      # skirting board
    "t": (43, 33, 51, 255),      # wall top (#2B2133 background colour)
    "T": (58, 46, 68, 255),      # wall top edge
    "r": (190, 70, 70, 255),     # mat red
    "R": (140, 46, 52, 255),     # mat dark red
    "c": (232, 224, 208, 255),   # cream lettering
}

TILES = {
    "floor": [
        "wwwwwwwWlwwwwwww",
        "wwwwwwwWwwwwwwww",
        "wwwwwwwWwwwwwwww",
        "WWWWWWWWWWWWWWWW",
        "wwwlwwwwwwwwwWww",
        "wwwwwwwwwwwwwWww",
        "wwwwwwwwwwwwwWww",
        "WWWWWWWWWWWWWWWW",
        "wwwwwWwwwwwwwlww",
        "wwwwwWwwwwwwwwww",
        "wwwwwWwwwwwwwwww",
        "WWWWWWWWWWWWWWWW",
        "wlwwwwwwwwwWwwww",
        "wwwwwwwwwwwWwwww",
        "wwwwwwwwwwwWwwww",
        "WWWWWWWWWWWWWWWW",
    ],
    "floor_worn": [
        "wwwwwwwWlwwwwwww",
        "wwwwwwwWwwwwwwww",
        "wwwwwwwWwwwwwwww",
        "WWWWWWWWWWWWWWWW",
        "wwwlwxxxwwwwwWww",
        "wwwwxxxxxwwwwWww",
        "wwwwwxxxwwwwwWww",
        "WWWWWWWWWWWWWWWW",
        "wwwwwWwwwwwwwlww",
        "wwwwwWwwkwwwwwww",
        "wwwwwWwwwkkwwwww",
        "WWWWWWWWWWWkWWWW",
        "wlwwwwwwwwwWkwww",
        "wwwwwwwwwwwWwwww",
        "wwwwwwwwwwwWwwww",
        "WWWWWWWWWWWWWWWW",
    ],
    "wall": [
        "pPpppPpppPpppPpp",
        "pPpppPpppPpppPpp",
        "pPpppPpppPpppPpp",
        "pPpppPpppPpqqPpp",
        "pPpppPpppPpqqqpp",
        "pPpppPpppPppqqpp",
        "pPpppPpppPpppPpp",
        "pPpppPpppPpppPpp",
        "pPpppPpppPpppPpp",
        "pPqqpPpppPpppPpp",
        "pPqqqPpppPpppPpp",
        "pPpqpPpppPpppPpp",
        "pPpppPpppPpppPpp",
        "ssssssssssssssss",
        "ssssssssssssssss",
        "kkkkkkkkkkkkkkkk",
    ],
    "wall_top": [
        "tttttttttttttttt",
        "tttttttttttttttt",
        "ttTttttttttttttt",
        "tttttttttttTtttt",
        "tttttttttttttttt",
        "tttttTtttttttttt",
        "tttttttttttttttt",
        "tttttttttttttttT",
        "tttttttttttttttt",
        "tTtttttttTtttttt",
        "tttttttttttttttt",
        "tttttttttttttttt",
        "ttttttTttttttttt",
        "tttttttttttttttt",
        "ttttttttttttTttt",
        "tttttttttttttttt",
    ],
    "doormat": [
        "wwwwwwwWlwwwwwww",
        "wwwwwwwWwwwwwwww",
        "wRRRRRRRRRRRRRRw",
        "wRrrrrrrrrrrrrRw",
        "wRrrrrrrrrrrrrRw",
        "wRrcrrcrcrcrcrRw",
        "wRrcrcrrcrcrcrRw",
        "wRrcrrcrcrcrcrRw",
        "wRrrrrrrrrrrrrRw",
        "wRrrrrrrrrrrrrRw",
        "wRRRRRRRRRRRRRRw",
        "WWWWWWWWWWWWWWWW",
        "wlwwwwwwwwwWwwww",
        "wwwwwwwwwwwWwwww",
        "wwwwwwwwwwwWwwww",
        "WWWWWWWWWWWWWWWW",
    ],
}

img = Image.new("RGBA", (16 * len(TILES), 16))
for i, (name, rows) in enumerate(TILES.items()):
    assert len(rows) == 16, name
    for y, row in enumerate(rows):
        assert len(row) == 16, (name, y, row)
        for x, ch in enumerate(row):
            img.putpixel((i * 16 + x, y), COLORS[ch])
OUT.parent.mkdir(parents=True, exist_ok=True)
img.save(OUT)
print("Saved", OUT)
