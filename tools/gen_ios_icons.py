#!/usr/bin/env python3
"""Gerador dos ícones do iOS do Privox (ADR-080).

Porta fiel do `PrivoxMarkPainter` (progress = 1) de
lib/features/about/privox_mark.dart para cairo. Existe porque o gerador do
Android (tools/gen_launcher_icons_test.dart, ADR-046) roda sob o Flutter e
esta entrega foi feita sem Flutter disponível. A fidelidade foi conferida
contra store/play/icon_512.png (diferença média de 0,07 em 255 por canal).

Uso, na RAIZ do projeto:

    pip install cairocffi pillow numpy
    python3 tools/gen_ios_icons.py

Escreve os 15 PNGs de ios/Runner/Assets.xcassets/AppIcon.appiconset (mesmos
nomes do Contents.json, RGB sem transparência, quadrado de ponta a ponta: o
iOS aplica a máscara de cantos). A marca ocupa 80% do lado, como no ícone da
Play. Se o painter mudar, rode de novo e compare com o ícone da Play.
"""
import json
import math
import os
import sys

import cairocffi as cairo
import numpy as np
from PIL import Image

MARK_FRACTION = 0.80
ICONSET = "ios/Runner/Assets.xcassets/AppIcon.appiconset"
PLAY_ICON = "store/play/icon_512.png"

PINK = (0xFB / 255, 0xB7 / 255, 0xC4 / 255)
BLUE = (0x56 / 255, 0xB2 / 255, 0xCB / 255)
BEIGE = (0xFE / 255, 0xFE / 255, 0xE9 / 255)
WHITE = (1.0, 1.0, 1.0)

BOX_PINK = (0.22, 0.23, 0.56, 0.44)   # left, top, right, bottom
BOX_BLUE = (0.44, 0.47, 0.78, 0.68)


def _bubble(ctx, s, color, box, tail_left, tail_right, tip):
    l, t, r_, b = (v * s for v in box)
    r = s * 0.075
    ctx.new_path()
    ctx.move_to(l + r, t)
    ctx.line_to(r_ - r, t)
    ctx.arc(r_ - r, t + r, r, -math.pi / 2, 0)
    ctx.line_to(r_, b - r)
    ctx.arc(r_ - r, b - r, r, 0, math.pi / 2)
    ctx.line_to(s * tail_right, b)
    ctx.line_to(s * tip[0], s * tip[1])
    ctx.line_to(s * tail_left, b)
    ctx.line_to(l + r, b)
    ctx.arc(l + r, b - r, r, math.pi / 2, math.pi)
    ctx.line_to(l, t + r)
    ctx.arc(l + r, t + r, r, math.pi, 3 * math.pi / 2)
    ctx.close_path()
    ctx.set_source_rgb(*BEIGE)
    ctx.fill_preserve()
    ctx.set_source_rgb(*color)
    ctx.set_line_width(s * 0.03)
    ctx.set_line_cap(cairo.LINE_CAP_ROUND)
    ctx.set_line_join(cairo.LINE_JOIN_ROUND)
    ctx.stroke()


def draw_mark(ctx, ox, oy, s):
    """Marca completa no quadrado de lado s, canto superior esquerdo em (ox, oy)."""
    ctx.save()
    ctx.translate(ox, oy)
    c = s / 2
    ctx.set_source_rgb(*WHITE)
    ctx.arc(c, c, s * 0.44, 0, 2 * math.pi)
    ctx.fill()
    ctx.set_source_rgb(*PINK)
    ctx.set_line_width(s * 0.014)
    ctx.set_line_cap(cairo.LINE_CAP_ROUND)
    ctx.arc(c, c, s * 0.46, 0, 2 * math.pi)
    ctx.stroke()
    _bubble(ctx, s, PINK, BOX_PINK, 0.28, 0.37, (0.25, 0.53))
    _bubble(ctx, s, BLUE, BOX_BLUE, 0.63, 0.72, (0.75, 0.77))
    for box, color in ((BOX_PINK, PINK), (BOX_BLUE, BLUE)):
        w = box[2] - box[0]
        cx = (box[0] + box[2]) / 2
        cy = (box[1] + box[3]) / 2
        gap = w * 0.22
        ctx.set_source_rgb(*color)
        for i in (-1, 0, 1):
            ctx.arc(s * (cx + i * gap), s * cy, s * 0.022, 0, 2 * math.pi)
            ctx.fill()
    ctx.restore()


def square_icon(px, fraction):
    surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, px, px)
    ctx = cairo.Context(surf)
    ctx.set_source_rgb(*BEIGE)
    ctx.paint()
    side = px * fraction
    off = (px - side) / 2
    draw_mark(ctx, off, off, side)
    return surf


def to_rgb_image(surf):
    w, h = surf.get_width(), surf.get_height()
    buf = np.frombuffer(surf.get_data(), dtype=np.uint8).reshape(h, surf.get_stride() // 4, 4)[:, :w, :]
    # cairo ARGB32 little-endian = BGRA em memória
    rgb = buf[:, :, [2, 1, 0]].copy()
    return Image.fromarray(rgb, "RGB")


def main():
    if not os.path.isfile("pubspec.yaml") or not os.path.isdir(ICONSET):
        sys.exit("Rode na raiz do projeto do Privox.")
    with open(os.path.join(ICONSET, "Contents.json"), encoding="utf-8") as f:
        images = json.load(f)["images"]
    done = {}
    for im in images:
        px = int(round(float(im["size"].split("x")[0]) * int(im["scale"][0])))
        name = im["filename"]
        if name in done:
            continue
        done[name] = px
        to_rgb_image(square_icon(px, MARK_FRACTION)).save(os.path.join(ICONSET, name))
    print("Ícones gravados: %d arquivos em %s" % (len(done), ICONSET))
    if os.path.isfile(PLAY_ICON):
        play = Image.open(PLAY_ICON).convert("RGBA")
        base = Image.new("RGBA", play.size, (255, 255, 255, 255))
        base.alpha_composite(play)
        mine = to_rgb_image(square_icon(play.size[0], MARK_FRACTION))
        diff = np.abs(np.asarray(mine).astype(int) - np.asarray(base.convert("RGB")).astype(int))
        print("Conferência com o ícone da Play: diferença média %.2f de 255" % diff.mean())


if __name__ == "__main__":
    main()
