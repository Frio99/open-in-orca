"""Recolor Orca's icon: keep the silver mark, turn the black background deep-sea teal.

Usage (needs Pillow and NumPy):
  iconutil -c iconset -o orig.iconset icon.icns        # icon.icns from stablyai/orca resources/build/
  python3 resources/recolor.py orig.iconset teal.iconset 0E6E7A 06343C
  iconutil -c icns -o resources/AppIcon.icns teal.iconset
"""
import os
import sys

import numpy as np
from PIL import Image

src, dst, top, bottom = sys.argv[1:5]
hex_rgb = lambda h: np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], float)
top, bottom = hex_rgb(top), hex_rgb(bottom)
os.makedirs(dst, exist_ok=True)
for name in os.listdir(src):
    im = np.asarray(Image.open(os.path.join(src, name)).convert("RGBA")).astype(float)
    h = im.shape[0]
    rgb, alpha = im[..., :3], im[..., 3:]
    lum = rgb.mean(axis=2, keepdims=True)
    # Dark pixels are background and get the gradient; the bright silver mark stays as it is.
    t = np.clip((lum - 45) / (130 - 45), 0, 1)
    t = t * t * (3 - 2 * t)
    y = np.linspace(0, 1, h).reshape(h, 1, 1)
    gradient = top * (1 - y) + bottom * y
    shade = np.clip(lum / 40.0, 0, 1.6)  # keep the original rim and vignette
    background = np.clip(gradient * (0.55 + 0.45 * shade), 0, 255)
    out = background * (1 - t) + rgb * t
    Image.fromarray(np.concatenate([out, alpha], axis=2).round().astype(np.uint8)).save(os.path.join(dst, name))
