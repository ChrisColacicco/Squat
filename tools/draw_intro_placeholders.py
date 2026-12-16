"""Draws placeholder pictures for the intro cutscene into assets/cutscenes/intro/.
Run from the project folder:  python tools/draw_intro_placeholders.py
Each picture is 640x360 (the full game screen). The bottom ~96 px sit behind
the text box, so keep the important stuff in the top part.
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

OUT = Path("assets/cutscenes/intro")
OUT.mkdir(parents=True, exist_ok=True)
FONT = "assets/fonts/PressStart2P-Regular.ttf"
W, H = 640, 360


def new(bg):
    img = Image.new("RGB", (W, H), bg)
    d = ImageDraw.Draw(img)
    d.fontmode = "1"  # no smoothing
    return img, d


def text(d, xy, s, size, fill, anchor="la"):
    d.text(xy, s, font=ImageFont.truetype(FONT, size), fill=fill, anchor=anchor)


# 1. The office: grey cubicle, spreadsheet, clock at 9:14, sad plant.
img, d = new((92, 98, 108))
for x in range(0, W, 160):  # ceiling lights
    d.rectangle((x + 40, 0, x + 120, 8), fill=(220, 230, 225))
d.rectangle((0, 200, W, H), fill=(70, 72, 80))              # carpet
d.rectangle((40, 60, 600, 230), fill=(120, 124, 132))       # cubicle wall
d.rectangle((40, 60, 600, 66), fill=(100, 104, 112))
d.rectangle((60, 210, 580, 230), fill=(150, 130, 100))      # desk
d.rectangle((210, 90, 430, 200), fill=(40, 40, 48))         # monitor
d.rectangle((218, 98, 422, 192), fill=(225, 235, 225))      # screen
for y in range(104, 190, 8):                                 # spreadsheet rows
    d.line((218, y, 422, y), fill=(170, 190, 170))
for x in range(250, 422, 34):
    d.line((x, 98, x, 192), fill=(170, 190, 170))
d.rectangle((300, 200, 340, 210), fill=(40, 40, 48))        # monitor stand
d.ellipse((480, 76, 540, 136), fill=(230, 230, 225), outline=(40, 40, 48), width=3)  # clock
d.line((510, 106, 510, 84), fill=(40, 40, 48), width=3)     # minute hand (~9:14)
d.line((510, 106, 494, 104), fill=(40, 40, 48), width=3)    # hour hand
d.rectangle((96, 176, 120, 210), fill=(160, 90, 60))        # plant pot
d.polygon([(108, 176), (92, 150), (104, 170)], fill=(120, 130, 70))
d.polygon([(108, 176), (128, 156), (112, 172)], fill=(140, 130, 60))
text(d, (70, 80), "SYNERGEX", 8, (90, 94, 102))
img.save(OUT / "office.png")

# 2. The letter: real paper, on the desk.
img, d = new((150, 130, 100))
d.rectangle((150, 24, 490, 260), fill=(236, 230, 214))      # paper
d.rectangle((150, 24, 490, 30), fill=(210, 200, 180))
text(d, (320, 44), "LAW OFFICES OF", 8, (60, 50, 50), "ma")
text(d, (320, 58), "GRIM & GRIMMER", 8, (60, 50, 50), "ma")
d.line((170, 76, 470, 76), fill=(60, 50, 50), width=1)
for i, w in enumerate([260, 290, 240, 280, 200, 270, 150]):  # pretend writing
    d.rectangle((174, 92 + i * 16, 174 + w, 96 + i * 16), fill=(150, 140, 130))
text(d, (174, 210), "RE: ESTATE OF IAN", 8, (140, 40, 40))
d.ellipse((420, 200, 470, 250), outline=(170, 50, 50), width=3)  # wax-ish seal
img.save(OUT / "letter.png")

# 3. Quitting: empty desk, a box of stuff, the EXIT sign.
img, d = new((92, 98, 108))
d.rectangle((0, 200, W, H), fill=(70, 72, 80))
d.rectangle((420, 60, 560, 230), fill=(60, 62, 70))         # door
d.rectangle((540, 140, 548, 150), fill=(200, 190, 120))     # handle
d.rectangle((450, 30, 530, 52), fill=(30, 30, 30))          # exit sign
text(d, (490, 37), "EXIT", 8, (80, 230, 120), "ma")
d.rectangle((120, 150, 260, 230), fill=(170, 130, 80))      # cardboard box
d.line((120, 150, 260, 150), fill=(130, 95, 55), width=3)
d.rectangle((150, 120, 160, 150), fill=(160, 90, 60))       # the plant, coming too
d.polygon([(155, 120), (140, 96), (152, 116)], fill=(120, 130, 70))
d.rectangle((190, 132, 236, 150), fill=(225, 235, 225))     # mug
img.save(OUT / "quit.png")

# 4. The drive: night road, moon, telephone poles, a small car.
img, d = new((26, 20, 40))
for x, y in [(60, 30), (130, 70), (220, 20), (380, 50), (450, 15), (560, 80), (300, 90)]:
    d.rectangle((x, y, x + 1, y + 1), fill=(230, 225, 210))
d.ellipse((500, 24, 560, 84), fill=(236, 230, 200))
d.rectangle((0, 170, W, 230), fill=(40, 34, 52))            # hills
d.rectangle((0, 210, W, H), fill=(48, 44, 52))              # road
for x in range(0, W, 64):
    d.rectangle((x, 250, x + 32, 254), fill=(220, 200, 90))
for x in range(40, W, 160):                                  # telephone poles
    d.rectangle((x, 110, x + 4, 210), fill=(70, 56, 60))
    d.rectangle((x - 12, 116, x + 16, 120), fill=(70, 56, 60))
d.line((0, 124, W, 124), fill=(70, 56, 60))
d.rectangle((250, 222, 360, 250), fill=(170, 60, 60))       # car body
d.polygon([(270, 222), (285, 204), (330, 204), (345, 222)], fill=(150, 50, 55))
d.rectangle((290, 208, 326, 220), fill=(120, 150, 170))     # window
d.ellipse((262, 242, 282, 262), fill=(20, 20, 24))
d.ellipse((328, 242, 348, 262), fill=(20, 20, 24))
d.rectangle((356, 228, 362, 236), fill=(255, 240, 160))     # headlight
d.rectangle((246, 216, 252, 222), fill=(90, 80, 70))        # mattress on the roof?
d.rectangle((268, 196, 348, 204), fill=(200, 190, 170))
img.save(OUT / "drive.png")

# 5. Arriving: dusk, the town sign.
img, d = new((214, 110, 90))
d.rectangle((0, 0, W, 60), fill=(120, 70, 100))
d.rectangle((0, 60, W, 120), fill=(180, 90, 90))
d.rectangle((0, 200, W, H), fill=(70, 80, 60))              # grass
for x, h in [(20, 60), (90, 80), (150, 50), (470, 70), (540, 90), (600, 55)]:  # houses
    d.rectangle((x, 200 - h, x + 50, 200), fill=(60, 44, 60))
    d.polygon([(x - 4, 200 - h), (x + 25, 180 - h), (x + 54, 200 - h)], fill=(50, 36, 50))
d.rectangle((260, 150, 268, 230), fill=(90, 70, 50))        # sign posts
d.rectangle((372, 150, 380, 230), fill=(90, 70, 50))
d.rectangle((220, 80, 420, 160), fill=(70, 110, 80))        # sign
d.rectangle((226, 86, 414, 154), outline=(232, 224, 208), width=2)
text(d, (320, 96), "WELCOME TO", 8, (232, 224, 208), "ma")
text(d, (320, 112), "SUFFERING", 16, (232, 224, 208), "ma")
text(d, (320, 136), "POP. 2,113", 8, (232, 224, 208), "ma")
d.line((380, 150, 404, 132), fill=(214, 72, 72), width=3)  # graffiti scrawl
d.line((392, 152, 410, 140), fill=(214, 72, 72), width=2)
img.save(OUT / "arrive.png")
print("Intro placeholders drawn.")
