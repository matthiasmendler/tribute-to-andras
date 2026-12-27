"""Draw the flight helmet pickup at Doom sprite resolution."""
from pathlib import Path
import struct
from PIL import Image, ImageDraw, PngImagePlugin

image = Image.new("RGBA", (40, 36))
draw = ImageDraw.Draw(image)
ink, shade, shell, ivory = "#18132a", "#686080", "#c5bdc0", "#fff4d9"
red, orange = "#a52c30", "#ff6237"
# Padded rim and ceramic dome
draw.ellipse((2, 0, 37, 35), ink)
draw.ellipse((3, 1, 36, 32), shade)
draw.ellipse((4, 1, 34, 29), shell)
draw.ellipse((6, 2, 30, 21), ivory)
for x in (10, 25):
    draw.polygon([(x, 14), (x+2, 3), (x+5, 2), (x+4, 14)], red)
    draw.line((x+1, 13, x+3, 4), orange)
# Raised central ridge and split violet insignia
draw.rounded_rectangle((15, 0, 24, 15), 3, shell, ink)
draw.rectangle((17, 1, 21, 12), ivory)
draw.polygon([(16, 5), (19, 8), (23, 4), (20, 11)], "#8428c9")
draw.rectangle((5, 14, 34, 30), ink)
for x in (1, 30):
    draw.rounded_rectangle((x, 16, x+8, 32), 3, shade, ink)
    draw.rounded_rectangle((x+1, 17, x+6, 29), 2, shell)
    draw.rectangle((x+2, 19, x+5, 26), red)
    draw.rectangle((x+2, 20, x+4, 24), orange)
    draw.line((x+2, 28, x+5, 28), ink)
# Amber visor with reflected light and a breathing gap
draw.polygon([(7, 16), (32, 16), (29, 25), (24, 26), (20, 23),
              (15, 26), (10, 25)], "#903323")
draw.polygon([(8, 17), (31, 17), (29, 21), (11, 23)], "#ed7218")
draw.line((10, 18, 28, 18), "#ffcb48")
draw.line((12, 21, 15, 17), ivory, 2)
draw.line((16, 21, 19, 17), ivory)
draw.line((6, 14, 33, 14), ivory, 2)
draw.line((12, 30, 17, 32), shade, 2)
draw.line((26, 30, 21, 32), shade, 2)
draw.rectangle((18, 31, 21, 34), "#ac69ff")
info = PngImagePlugin.PngInfo()
info.add(b"grAb", struct.pack(">ii", 20, 36))
image.save(Path(__file__).resolve().parents[1] / "modules/weapons/shared/sprites/TFHLA0.png",
           pnginfo=info)
