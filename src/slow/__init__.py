"""Long exposure, Tv slots, countdown and localized controls."""

import struct

from common import asm, bridge_asm, localize, menu, packet, put, sections, source, text

# Seconds, camera Tv key, original display index.
SLOTS = [
    (60, -144, 67),
    (90, -156, 69),
    (120, -168, 70),
    (180, -180, 71),
    (240, -192, 72),
    (300, -200, 73),
    (480, -216, 74),
    (600, -224, 75),
    (720, -232, 76),
    (900, -240, 68),
]
PIC = 0xC3100000


def build(stock, lang):
    body = bytearray(0x3000)
    fragments = sections("slow/core.s")
    for name, start, end in [
        ("control", 0, 0x300),
        ("slots", 0x300, 0x380),
        ("match", 0x380, 0x500),
    ]:
        put(body, start, asm(fragments[name], PIC + start), end)
    table = stock[0x1E8B6F4:0x1E8BDF4]
    rows = b"".join(struct.pack("<4i", 0, tv, 0x7FFFFFFF, 0) for _, tv, _ in reversed(SLOTS))
    put(body, 0x500, table[:48] + rows + table[48:], 0xD00)
    keys = b"".join(struct.pack("<iII", tv, i, sec) for sec, tv, i in SLOTS)
    put(body, 0xD00, keys, 0xF00)
    runtime = asm(text("slow/countdown.s"), 0)
    exports = [0x1000 + value for value in struct.unpack_from("<17I", runtime)]
    struct.pack_into("<4I17I", body, 0xF00, 0, 0x4C455631, 0x314D4443, 0x03801013, *exports)
    put(body, 0x1000, runtime, 0x2000)
    raw = menu(source("slow/menus.json")[lang], 0x600, stock)
    put(body, 0x2000, localize("slow/menu.s", raw, 0, lang, bridge_asm), len(body))
    return packet(body)
