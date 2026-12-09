#!/usr/bin/env python3
"""Draws the pattern figures of the pensamento-computacional module.

The figures are the project's own illustrations (CC BY 4.0). Patterns never
depend on color: every shape is dark gray on white, and what changes is the
shape, the number of dots or the direction of an arrow.

Usage, from the repository root (needs Pillow):

    python3 tool/content/draw_pattern_figures.py content/modules/pensamento-computacional/media

Each figure's alt text lives in the module.json; keep both in sync.
"""

import math
import os
import sys

from PIL import Image, ImageDraw, ImageFont

INK = (26, 26, 26)
PAPER = (255, 255, 255)

# Sizes at scale 1, in pixels.
FRAME = 104  # side of each square frame
GAP = 8  # space between frames
LINE = 6  # stroke width of the shapes
BORDER = 2  # stroke width of the frames

SEQUENCE_SCALE = 1  # the longest sequence must stay within 1024 px
OPTION_SCALE = 2  # answer options are shown alone, so they are drawn bigger


class Sheet:
    """A row of square frames drawn at a given scale."""

    def __init__(self, frames, scale):
        self.s = scale
        width = (GAP + frames * (FRAME + GAP)) * scale
        height = (FRAME + 2 * GAP) * scale
        self.image = Image.new('RGB', (width, height), PAPER)
        self.draw = ImageDraw.Draw(self.image)

    def box(self, index):
        s = self.s
        left = (GAP + index * (FRAME + GAP)) * s
        return (left, GAP * s, left + FRAME * s, (GAP + FRAME) * s)

    def frame(self, box, dashed=False):
        width = BORDER * self.s
        if not dashed:
            self.draw.rectangle(box, outline=INK, width=width)
            return
        left, top, right, bottom = box
        step = 10 * self.s
        for x in range(left, right, 2 * step):
            end = min(x + step, right)
            self.draw.line([(x, top), (end, top)], fill=INK, width=width)
            self.draw.line([(x, bottom), (end, bottom)], fill=INK, width=width)
        for y in range(top, bottom, 2 * step):
            end = min(y + step, bottom)
            self.draw.line([(left, y), (left, end)], fill=INK, width=width)
            self.draw.line([(right, y), (right, end)], fill=INK, width=width)

    def question_mark(self, box):
        self.frame(box, dashed=True)
        font = ImageFont.load_default(size=64 * self.s)
        center = ((box[0] + box[2]) / 2, (box[1] + box[3]) / 2)
        self.draw.text(center, '?', fill=INK, font=font, anchor='mm')

    def shape(self, box, kind):
        s = self.s
        pad = 22 * s
        x0, y0, x1, y1 = box[0] + pad, box[1] + pad, box[2] - pad, box[3] - pad
        if kind == 'circle':
            self.draw.ellipse((x0, y0, x1, y1), outline=INK, width=LINE * s)
        elif kind == 'square':
            self.draw.rectangle((x0, y0, x1, y1), outline=INK, width=LINE * s)
        elif kind == 'triangle':
            points = [((x0 + x1) / 2, y0), (x1, y1), (x0, y1)]
            self.draw.polygon(points, outline=INK, width=LINE * s)
        else:
            raise ValueError(kind)

    def dots(self, box, count):
        s = self.s
        radius = 7 * s
        cell = 26 * s
        columns = 3
        rows = math.ceil(count / columns)
        cx0 = (box[0] + box[2]) / 2
        cy0 = (box[1] + box[3]) / 2 - (rows - 1) * cell / 2
        for i in range(count):
            row = i // columns
            in_row = min(columns, count - row * columns)
            cx = cx0 + ((i % columns) - (in_row - 1) / 2) * cell
            cy = cy0 + row * cell
            self.draw.ellipse(
                (cx - radius, cy - radius, cx + radius, cy + radius), fill=INK
            )

    def arrow(self, box, direction):
        s = self.s
        cx = (box[0] + box[2]) / 2
        cy = (box[1] + box[3]) / 2
        half = (FRAME / 2 - 20) * s
        # Drawn pointing up, then turned clockwise.
        shaft = [(0, half), (0, -half + 22 * s)]
        head = [(0, -half), (-20 * s, -half + 26 * s), (20 * s, -half + 26 * s)]
        angle = math.radians({'up': 0, 'right': 90, 'down': 180, 'left': 270}[direction])

        def turn(point):
            x, y = point
            return (
                cx + x * math.cos(angle) - y * math.sin(angle),
                cy + x * math.sin(angle) + y * math.cos(angle),
            )

        self.draw.line([turn(p) for p in shaft], fill=INK, width=LINE * s)
        self.draw.polygon([turn(p) for p in head], fill=INK)

    def save(self, out_dir, name):
        path = os.path.join(out_dir, name + '.webp')
        self.image.save(path, 'WEBP', lossless=True, method=6)
        print(path, os.path.getsize(path), 'bytes', self.image.size)


def sequence(out_dir, name, items, draw_item):
    sheet = Sheet(len(items) + 1, SEQUENCE_SCALE)
    for i, item in enumerate(items):
        box = sheet.box(i)
        sheet.frame(box)
        draw_item(sheet, box, item)
    sheet.question_mark(sheet.box(len(items)))
    sheet.save(out_dir, name)


def option(out_dir, name, item, draw_item):
    sheet = Sheet(1, OPTION_SCALE)
    box = sheet.box(0)
    sheet.frame(box)
    draw_item(sheet, box, item)
    sheet.save(out_dir, name)


def main(out_dir):
    os.makedirs(out_dir, exist_ok=True)
    shapes = ['circle', 'square', 'triangle'] * 2 + ['circle', 'square']
    sequence(out_dir, 'sequence-shapes', shapes, Sheet.shape)
    sequence(out_dir, 'sequence-dots', [1, 3, 5, 7], Sheet.dots)
    arrows = ['up', 'right', 'down', 'left', 'up']
    sequence(out_dir, 'sequence-arrows', arrows, Sheet.arrow)
    for kind in ['circle', 'square', 'triangle']:
        option(out_dir, 'shape-' + kind, kind, Sheet.shape)
    for direction in ['up', 'right', 'down', 'left']:
        option(out_dir, 'arrow-' + direction, direction, Sheet.arrow)


if __name__ == '__main__':
    if len(sys.argv) != 2:
        sys.exit('usage: draw_pattern_figures.py <output-dir>')
    main(sys.argv[1])
