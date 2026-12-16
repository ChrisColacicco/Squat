"""Draws the placeholder character layers (16x32 each) into assets/characters/.
Run from the project folder:  python tools/draw_character_parts.py
Every layer lines up on the same 16x32 grid and is stacked in this order:
skin (tinted with the skin colour), face/outline, pants, shirt, hair.
"""
from pathlib import Path
from PIL import Image

OUT = Path("assets/characters")

COLORS = {
    ".": (0, 0, 0, 0),
    "k": (20, 14, 24, 255),      # outline
    "S": (255, 255, 255, 255),   # skin (white, tinted in game)
    "s": (205, 205, 205, 255),   # skin shadow
    "e": (20, 14, 24, 255),      # eyes
    "m": (120, 60, 60, 255),     # mouth
    "c": (232, 224, 208, 255), "C": (190, 180, 165, 255),   # cream
    "j": (46, 40, 56, 255), "J": (70, 62, 82, 255),         # leather
    "t": (200, 200, 210, 255),                               # studs
    "g": (70, 120, 80, 255), "G": (50, 90, 60, 255),         # green
    "b": (60, 80, 120, 255), "B": (44, 58, 92, 255),         # denim
    "r": (190, 50, 55, 255), "R": (140, 30, 40, 255),        # red
    "d": (36, 30, 40, 255), "D": (26, 20, 30, 255),          # black cloth
    "o": (30, 24, 30, 255), "O": (60, 52, 60, 255),          # boots
    "y": (226, 200, 70, 255), "Y": (180, 150, 40, 255),      # yellow
    "h": (60, 40, 30, 255), "H": (40, 26, 20, 255),          # brown hair
    "p": (220, 90, 160, 255), "P": (170, 60, 120, 255),      # pink
}

EMPTY = "................"


def grid(rows_by_number):
    """Build a 32-row grid from {row_number: "16 chars"}; other rows empty."""
    rows = [EMPTY] * 32
    for n, row in rows_by_number.items():
        assert len(row) == 16, (n, row, len(row))
        rows[n] = row
    return rows


def save(name, rows, only=None):
    """Save a grid as a PNG. `only` limits which characters get drawn."""
    img = Image.new("RGBA", (16, 32))
    for y, row in enumerate(rows):
        for x, ch in enumerate(row):
            if ch == "." or (only and ch not in only):
                continue
            img.putpixel((x, y), COLORS[ch])
    path = OUT / f"{name}.png"
    path.parent.mkdir(parents=True, exist_ok=True)
    img.save(path)


# --- Body: one drawing, split into a tinted skin layer and an untinted face/outline layer.
body = grid({
    4:  ".....kkkkkk.....",
    5:  "....kSSSSSSk....",
    6:  "....kSSSSSSk....",
    7:  "....kSeSSeSk....",
    8:  "....kSSSSSSk....",
    9:  "....kSSmmSsk....",
    10: ".....ksSSsk.....",
    11: "......ksSk......",
    12: ".....kSSSSk.....",
    13: "....kSSSSSSk....",
    14: "...kSkSSSSkSk...",
    15: "...kSkSSSSkSk...",
    16: "...kSkSSSSkSk...",
    17: "...kSkSSSSkSk...",
    18: "...kSkSSSSkSk...",
    19: "...kskSSSSksk...",
    20: "....kkSSSSkk....",
    21: "....kSSkkSSk....",
    22: "....kSSkkSSk....",
    23: "....kSSkkSSk....",
    24: "....kSSkkSSk....",
    25: "....kSSkkSSk....",
    26: "....kSSkkSSk....",
    27: "....kssk.kssk...",
    28: "....kSSk.kSSk...",
    29: "....kSSk.kSSk...",
    30: "....kkkk.kkkk...",
})
save("body/skin", body, only="Ss")
save("body/face", body, only="kem")

# --- Shirts (rows 12-20). Long sleeves cover the arms; hands stay visible at row 19.
save("shirts/leather_jacket", grid({
    12: ".....kjccjk.....",
    13: "....kjjccjjk....",
    14: "...kjJjccjJjk...",
    15: "...kjtjccjtjk...",
    16: "...kjJjccjJjk...",
    17: "...kjtjccjtjk...",
    18: "...kjJjCCjJjk...",
    19: "...k.kjJJjk.k...",
}))
save("shirts/band_tee", grid({
    12: ".....kddddk.....",
    13: "....kddddddk....",
    14: "...kddrrrrddk...",
    15: "...k.kdrdrk.k...",
    16: "....kdrrrrdk....",
    17: "....kddddddk....",
    18: "....kdDDDDdk....",
    19: ".....kdDDdk.....",
}))
save("shirts/hoodie", grid({
    12: "....kgGggGgk....",
    13: "....kggccggk....",
    14: "...kgkggggkgk...",
    15: "...kgkggggkgk...",
    16: "...kgkGGGGkgk...",
    17: "...kgkgGGgkgk...",
    18: "...kGkggggkGk...",
    19: "...k.kGGGGk.k...",
}))

# --- Pants (rows 20-30), boots included.
save("pants/jeans", grid({
    20: "....kBBBBBBk....",
    21: "....kbbbbbbk....",
    22: "....kbbkkbbk....",
    23: "....kbbkkbbk....",
    24: "....kbbkkbbk....",
    25: "....kbBkkbBk....",
    26: "....kbBkkbBk....",
    27: "....kbBk.kbBk...",
    28: "....kooo.kooo...",
    29: "...koOook.koOok.",
    30: "...kkkkkk.kkkkkk",
}))
save("pants/tartan", grid({
    20: "....kddddddk....",
    21: "....krRrrRrk....",
    22: "....krRkkRrk....",
    23: "....kRRkkRRk....",
    24: "....krRkkRrk....",
    25: "....kttkkttk....",
    26: "....krRkkRrk....",
    27: "....krRk.krRk...",
    28: "....kooo.kooo...",
    29: "...koOook.koOok.",
    30: "...kkkkkk.kkkkkk",
}))
save("pants/shorts", grid({
    20: "....kddddddk....",
    21: "....kddddddk....",
    22: "....kdDkkDdk....",
    23: "....kkkk.kkk....",
    28: "....kooo.kooo...",
    29: "...koOook.koOok.",
    30: "...kkkkkk.kkkkkk",
}))

# --- Hair (rows 0-10).
save("hair/mohawk", grid({
    0:  ".......rr.......",
    1:  "......rrR.......",
    2:  "......rrR.......",
    3:  ".....krrRk......",
    4:  ".....kkrrkk.....",
}))
save("hair/liberty_spikes", grid({
    0:  "...g...g...g....",
    1:  "...gg.gG..gG....",
    2:  "....gGgGgGgG....",
    3:  "....kgGgGgGk....",
    4:  ".....kkkkkk.....",
}))
save("hair/bob", grid({
    2:  ".....kkkkkk.....",
    3:  "....khhhhhhk....",
    4:  "...khhhhhhhhk...",
    5:  "...khHhhhhhhk...",
    6:  "...khk....khk...",
    7:  "...khk....khk...",
    8:  "...khk....khk...",
    9:  "...kHk....kHk...",
    10: "....k......k....",
}))
print("Character parts drawn.")
