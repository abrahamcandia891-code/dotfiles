#!/usr/bin/env python3
"""Genera miniaturas 16:9 (recortadas al centro) para el menú de fondos.
Uso: thumbs.py DIR_FONDOS DIR_CACHE  -> imprime líneas para wofi."""
import os, sys
import gi
gi.require_version("GdkPixbuf", "2.0")
from gi.repository import GdkPixbuf

W, H = 192, 108
src_dir, cache = sys.argv[1], sys.argv[2]
os.makedirs(cache, exist_ok=True)
exts = (".png", ".jpg", ".jpeg", ".webp")

for name in sorted(os.listdir(src_dir)):
    if not name.lower().endswith(exts):
        continue
    src = os.path.join(src_dir, name)
    thumb = os.path.join(cache, name + ".png")
    if not os.path.exists(thumb) or os.path.getmtime(thumb) < os.path.getmtime(src):
        try:
            pb = GdkPixbuf.Pixbuf.new_from_file(src)
        except Exception:
            continue
        scale = max(W / pb.get_width(), H / pb.get_height())
        sw, sh = max(W, round(pb.get_width() * scale)), max(H, round(pb.get_height() * scale))
        pb = pb.scale_simple(sw, sh, GdkPixbuf.InterpType.BILINEAR)
        pb = pb.new_subpixbuf((sw - W) // 2, (sh - H) // 2, W, H)
        pb.savev(thumb, "png", [], [])
    print(f"img:{thumb}:text:{name}")
