"""
A quotation's PDF (F25). Run by pdf.rs as `python3 -I`: the data comes as
JSON on stdin, the PDF goes to stdout. Customer text is set as plain text
(set_text, never markup). A4, in points.
"""
import base64
import datetime
import io
import json
import sys

import cairo
import gi
from PIL import Image

gi.require_version("Pango", "1.0")
gi.require_version("PangoCairo", "1.0")
from gi.repository import Pango, PangoCairo

doc = json.load(sys.stdin)
revision = doc["revision"]
draft = revision["draft"]
offer = draft["offer"]
recipient = draft["recipient"]

LEFT, RIGHT, WIDTH = 40, 555, 515
# The item table's columns: description, quantity × unit price, amount.
ITEM_W, QTY_X, QTY_W, AMOUNT_X, AMOUNT_W = 255, 304, 125, 440, 115
INK, RULE, MUTED = (0.14, 0.13, 0.11), (0.83, 0.81, 0.77), (0.42, 0.40, 0.37)

surface = cairo.PDFSurface(sys.stdout.buffer, 595, 842)
ctx = cairo.Context(surface)
y = 44
page = 1


def layout(text, width, size, bold=False, align=Pango.Alignment.LEFT):
    block = PangoCairo.create_layout(ctx)
    font = Pango.FontDescription()
    font.set_family("Noto Sans, DejaVu Sans, Sans")
    font.set_absolute_size(size * Pango.SCALE)
    if bold:
        font.set_weight(Pango.Weight.BOLD)
    block.set_font_description(font)
    block.set_width(int(width * Pango.SCALE))
    block.set_wrap(Pango.WrapMode.WORD_CHAR)
    block.set_alignment(align)
    block.set_text(text, -1)
    return block


def write(text, x, top, width, size=11, bold=False, align=Pango.Alignment.LEFT, colour=INK):
    block = layout(text, width, size, bold, align)
    ctx.set_source_rgb(*colour)
    ctx.move_to(x, top)
    PangoCairo.show_layout(ctx, block)
    ctx.set_source_rgb(*INK)
    return block.get_pixel_size()[1]


def rule(top):
    ctx.set_source_rgb(*RULE)
    ctx.rectangle(LEFT, top, WIDTH, 0.6)
    ctx.fill()
    ctx.set_source_rgb(*INK)


def footer():
    write(f'{doc["reference"]}  ·  Revision {revision["revision"]}', LEFT, 800, 400, 9, colour=MUTED)
    write(str(page), RIGHT - 40, 800, 40, 9, align=Pango.Alignment.RIGHT, colour=MUTED)


def room(height):
    """A new page when the next block doesn't fit on this one."""
    global y, page
    if y + height > 775:
        footer()
        ctx.show_page()
        page += 1
        y = 44
        return True
    return False


def paragraph(text, size=11, bold=False, colour=INK):
    global y
    block = layout(text, WIDTH, size, bold)
    # Each wrapped line has its own baseline. This also paginates long terms.
    ctx.set_source_rgb(*colour)
    for line in block.get_lines_readonly():
        height = size * 1.55
        if room(height):
            ctx.set_source_rgb(*colour)
        ctx.move_to(LEFT, y + size * 1.12)
        PangoCairo.show_layout_line(ctx, line)
        y += height
    ctx.set_source_rgb(*INK)
    y += 5


def money(paise):
    """₹1,95,000.00: Indian digit grouping."""
    whole, fractional = divmod(paise, 100)
    digits = str(whole)
    groups = [digits[-3:]]
    prefix = digits[:-3]
    while prefix:
        groups.insert(0, prefix[-2:])
        prefix = prefix[:-2]
    return f'₹{",".join(groups)}.{fractional:02d}'


def day(iso):
    """7 Dec 2026, as the website shows dates."""
    date = datetime.date.fromisoformat(iso)
    return f"{date.day} {date:%b %Y}"


def table_head():
    global y
    for text, x, width, align in (
        ("Item", LEFT, ITEM_W, Pango.Alignment.LEFT),
        ("Quantity × unit price", QTY_X, QTY_W, Pango.Alignment.LEFT),
        ("Amount", AMOUNT_X, AMOUNT_W, Pango.Alignment.RIGHT),
    ):
        write(text, x, y, width, 9, True, align, MUTED)
    y += 16
    rule(y)
    y += 6


def total_row(label, paise, size=11, bold=False):
    """A label on the left, its amount aligned with the item amounts."""
    global y
    height = size * 1.7
    room(height)
    write(label, LEFT, y, AMOUNT_X - LEFT - 10, size, bold)
    write(money(paise), AMOUNT_X, y, AMOUNT_W, size, bold, Pango.Alignment.RIGHT)
    y += height


# The company, as it was when this revision was issued.
if doc.get("logo"):
    image = Image.open(io.BytesIO(base64.b64decode(doc["logo"])))
    image.thumbnail((320, 160))
    buf = io.BytesIO()
    image.convert("RGBA").save(buf, format="PNG")
    buf.seek(0)
    logo = cairo.ImageSurface.create_from_png(buf)
    scale = min(110 / logo.get_width(), 45 / logo.get_height())
    ctx.save()
    ctx.translate(LEFT, y)
    ctx.scale(scale, scale)
    ctx.set_source_surface(logo)
    ctx.paint()
    ctx.restore()
    y += 52
paragraph(doc["name"], 17, True)
if doc["address"]:
    paragraph(doc["address"], 10, colour=MUTED)
paragraph(f'GSTIN {doc["gstin"]}  ·  {doc["phone"]}', 10, colour=MUTED)
y += 6
paragraph("Solar quotation", 26, True)
paragraph(f'{doc["reference"]}  ·  Revision {revision["revision"]}  ·  Issued {day(doc["date"])}')
paragraph(f'Valid until {day(draft["valid_until"])}')
y += 7

paragraph("For", 9, True, MUTED)
paragraph(recipient["name"], 14, True)
contact = "  ·  ".join(recipient[k] for k in ("phone", "email", "location") if recipient[k])
if contact:
    paragraph(contact)
y += 10

paragraph("Equipment and installation", 14, True)
table_head()
for item in offer["items"]:
    desc = item["description"]
    height = layout(desc, ITEM_W, 10).get_pixel_size()[1]
    # Avoid a description with many manual newlines creating a single oversized row.
    if height > 180:
        paragraph(desc, 10)
        desc, height = "", 0
    if room(max(height, 22) + 12):
        table_head()
    write(desc, LEFT, y, ITEM_W, 10)
    write(f'{item["quantity"]} × {money(item["unit_price"])}', QTY_X, y, QTY_W, 10)
    write(money(item["quantity"] * item["unit_price"]), AMOUNT_X, y, AMOUNT_W, 10, True, Pango.Alignment.RIGHT)
    y += max(height, 22) + 8
    rule(y)
    y += 5

y += 6
room(90)
total_row("Total, GST included", revision["total"], 13, True)
total_row("Estimated subsidy", offer["subsidy"])
total_row("Estimated cost to you after subsidy", revision["total"] - offer["subsidy"], 11, True)
paragraph(
    "Prices include GST. The subsidy is an estimate: it's paid by the government into "
    "your bank account after commissioning, and isn't deducted from this quotation.",
    9,
    colour=MUTED,
)
if offer["terms"].strip():
    y += 6
    room(55)
    paragraph("Terms and scope", 14, True)
    paragraph(offer["terms"])
footer()
surface.finish()
