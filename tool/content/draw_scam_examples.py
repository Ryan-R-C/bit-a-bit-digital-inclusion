#!/usr/bin/env python3
"""Draws the fake scam messages of the seguranca-e-golpes module.

The figures are the project's own illustrations (CC BY 4.0). They follow the
rules approved for the module:

- only fictitious names (such as "Banco Exemplo"), no real brand or logo;
- no real phone number and no working link: addresses use the reserved
  ".test" top-level domain (RFC 2606);
- every figure carries the label "EXEMPLO DE GOLPE", so it cannot be reused
  out of context;
- nothing depends on color: dark gray on white, with a light gray bubble.

Usage, from the repository root (needs Pillow and the DejaVu Sans fonts,
package fonts-dejavu-core on Debian and Ubuntu):

    python3 tool/content/draw_scam_examples.py content/modules/seguranca-e-golpes/media

Each figure's alt text lives in the module.json; keep both in sync.
"""

import os
import sys

from PIL import Image, ImageDraw, ImageFont

FONT_DIR = '/usr/share/fonts/truetype/dejavu'
REGULAR = os.path.join(FONT_DIR, 'DejaVuSans.ttf')
BOLD = os.path.join(FONT_DIR, 'DejaVuSans-Bold.ttf')

INK = (26, 26, 26)
PAPER = (255, 255, 255)
BUBBLE = (232, 232, 232)

WIDTH = 720
MARGIN = 24
TEXT_SIZE = 28
SMALL_SIZE = 22
LABEL_SIZE = 30
LINE_GAP = 10
LABEL = 'EXEMPLO DE GOLPE'

# Each message: (file name, header lines, message text).
MESSAGES = [
    (
        'scam-sms-package',
        ['Mensagem de texto (SMS)', 'De: Entregas Exemplo'],
        'Sua encomenda está retida. Pague hoje a taxa de R$ 9,90 '
        'ou ela será devolvida: http://entregas.exemplo.test/taxa',
    ),
    (
        'scam-chat-new-number',
        ['Aplicativo de mensagens', 'De: número desconhecido (com a foto do seu primo)'],
        'Oi, sou eu! Troquei de número, salva esse. Tô precisando de um Pix '
        'urgente de R$ 300, amanhã te devolvo. Não conta pra ninguém, tá?',
    ),
    (
        'scam-sms-code',
        ['Mensagem de texto (SMS)', 'De: Banco Exemplo'],
        'Detectamos um acesso estranho na sua conta. Para não ser bloqueada, '
        'responda em até 10 minutos com o código que acabamos de enviar.',
    ),
]


def wrap(draw, text, font, width):
    """Splits text into lines that fit in the given width."""
    lines, current = [], ''
    for word in text.split():
        candidate = word if not current else current + ' ' + word
        if draw.textlength(candidate, font=font) <= width:
            current = candidate
        else:
            lines.append(current)
            current = word
    if current:
        lines.append(current)
    return lines


def line_height(font):
    top, bottom = font.getbbox('ÁÇgjy')[1::2]
    return bottom - top + LINE_GAP


def draw_message(header, text):
    regular = ImageFont.truetype(REGULAR, TEXT_SIZE)
    small = ImageFont.truetype(REGULAR, SMALL_SIZE)
    bold = ImageFont.truetype(BOLD, LABEL_SIZE)
    probe = ImageDraw.Draw(Image.new('RGB', (1, 1)))

    pad = 20
    bubble_width = WIDTH - 2 * MARGIN
    body = wrap(probe, text, regular, bubble_width - 2 * pad)
    label_h = line_height(bold) + 2 * pad
    header_h = len(header) * line_height(small)
    body_h = len(body) * line_height(regular) + 2 * pad
    height = MARGIN + label_h + MARGIN + header_h + MARGIN // 2 + body_h + MARGIN

    image = Image.new('RGB', (WIDTH, height), PAPER)
    draw = ImageDraw.Draw(image)
    draw.rectangle((0, 0, WIDTH - 1, height - 1), outline=INK, width=2)

    # Label band: dark band with white bold text, framed so it reads on any
    # background and in grayscale.
    y = MARGIN
    draw.rectangle((MARGIN, y, WIDTH - MARGIN, y + label_h), fill=INK)
    label_w = draw.textlength(LABEL, font=bold)
    draw.text(((WIDTH - label_w) / 2, y + pad), LABEL, font=bold, fill=PAPER)
    y += label_h + MARGIN

    for line in header:
        draw.text((MARGIN, y), line, font=small, fill=INK)
        y += line_height(small)
    y += MARGIN // 2

    draw.rounded_rectangle(
        (MARGIN, y, MARGIN + bubble_width, y + body_h),
        radius=18,
        fill=BUBBLE,
        outline=INK,
        width=2,
    )
    y += pad
    for line in body:
        draw.text((MARGIN + pad, y), line, font=regular, fill=INK)
        y += line_height(regular)
    return image


def main():
    if len(sys.argv) != 2:
        sys.exit('usage: draw_scam_examples.py <media directory>')
    out = sys.argv[1]
    os.makedirs(out, exist_ok=True)
    for name, header, text in MESSAGES:
        image = draw_message(header, text)
        image.save(
            os.path.join(out, name + '.webp'), 'WEBP', lossless=True, method=6
        )
        print(name, image.size)


if __name__ == '__main__':
    main()
