"""Draws placeholder 64x64 character portraits into assets/portraits/.
Run from the project folder:  python tools/draw_portraits.py
A portrait's file name is the "speaker" id used in cutscene lines.
"""
from pathlib import Path
from PIL import Image, ImageDraw

OUT = Path("assets/portraits")
OUT.mkdir(parents=True, exist_ok=True)
K = (20, 14, 24)  # outline


def portrait(bg):
    img = Image.new("RGBA", (64, 64), bg)
    return img, ImageDraw.Draw(img)


def frame(d):
    d.rectangle((0, 0, 63, 63), outline=K)


# Mr. Grim, the lawyer: grey, gaunt, round glasses, black suit.
img, d = portrait((60, 52, 70, 255))
skin, shade = (214, 200, 186), (176, 160, 150)
d.rectangle((12, 50, 52, 63), fill=(30, 26, 34), outline=K)      # suit
d.polygon([(28, 50), (32, 63), (36, 50)], fill=(232, 224, 208))  # shirt
d.rectangle((31, 52, 33, 63), fill=(120, 30, 40))                # tie
d.rectangle((27, 42, 37, 51), fill=shade, outline=K)             # neck
d.ellipse((17, 10, 47, 46), fill=skin, outline=K)                # head
d.rectangle((20, 34, 24, 42), fill=shade)                        # hollow cheeks
d.rectangle((40, 34, 44, 42), fill=shade)
d.chord((16, 6, 48, 30), 180, 360, fill=(170, 168, 175), outline=K)  # grey hair
d.rectangle((17, 16, 20, 26), fill=(170, 168, 175))
d.rectangle((44, 16, 47, 26), fill=(170, 168, 175))
d.ellipse((20, 24, 30, 32), outline=K)                           # glasses
d.ellipse((34, 24, 44, 32), outline=K)
d.line((30, 28, 34, 28), fill=K)
d.rectangle((24, 27, 26, 29), fill=K)                            # eyes
d.rectangle((38, 27, 40, 29), fill=K)
d.line((27, 40, 37, 40), fill=(120, 60, 60))                     # thin mouth
frame(d)
img.save(OUT / "lawyer.png")

# The manager: big grin, headset, lanyard, blue shirt.
img, d = portrait((120, 140, 160, 255))
skin, shade = (236, 196, 160), (210, 165, 130)
d.rectangle((10, 50, 54, 63), fill=(110, 150, 200), outline=K)   # shirt
d.rectangle((30, 50, 34, 63), fill=(214, 72, 72))                # tie
d.line((22, 50, 30, 63), fill=(60, 60, 140), width=2)            # lanyard
d.rectangle((24, 58, 30, 63), fill=(232, 224, 208))              # badge
d.rectangle((27, 42, 37, 51), fill=shade, outline=K)             # neck
d.ellipse((15, 10, 49, 46), fill=skin, outline=K)                # head
d.chord((15, 7, 49, 28), 180, 360, fill=(140, 100, 50), outline=K)   # gelled hair
d.polygon([(26, 10), (40, 4), (44, 12)], fill=(140, 100, 50), outline=K)
d.rectangle((23, 25, 27, 28), fill=K)                            # eyes
d.rectangle((37, 25, 41, 28), fill=K)
d.chord((22, 30, 42, 42), 0, 180, fill=(250, 250, 245), outline=K)   # huge grin
d.arc((10, 14, 54, 44), 180, 360, fill=(40, 40, 48))             # headset band
d.rectangle((10, 26, 15, 34), fill=(40, 40, 48))                 # earpiece
d.line((13, 34, 22, 40), fill=(40, 40, 48), width=2)             # mic
frame(d)
img.save(OUT / "manager.png")
print("Portraits drawn.")
