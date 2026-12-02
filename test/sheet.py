import sys
from PIL import Image
a, b, cols = map(int, sys.argv[1:4]); O = "E:/ports/iw7-survival/test/out/"; ims = [Image.open(O + "shot%d.png" % i).resize((480, 270)) for i in range(a, b + 1)]
s = Image.new("RGB", (480 * cols, 270 * -(-len(ims) // cols)))
for i, im in enumerate(ims): s.paste(im, (480 * (i % cols), 270 * (i // cols)))
s.save(O + "sheet.png")
