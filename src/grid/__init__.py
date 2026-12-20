"""Grid drawing, menus and crop metadata."""

import binascii
import struct

from common import asm, packet, put, require, sections, source

from . import compile as grid

PIC = 0xC3100000


def build(stock, work):
    rom = source("grid/rom.json")
    crop, symbols = grid.compile_crop(work / "crop", PIC + 0x944)
    parts, api = grid.compile_overlay(work / "overlay", PIC, rom, stock, symbols)
    require(api["guide_submit"] == 0x2C5C, "Unexpected guide entry address")
    body = bytearray(0x4000)
    fragments = sections("grid/core.s")
    for name, offset, limit in [
        ("entry", 0, 16),
        ("init_entry", 16, 32),
        ("init", 32, 512),
        ("load", 512, 1280),
        ("crc", 1536, 1792),
        ("control", 1792, 2048),
        ("count", 2048, 0x8E0),
    ]:
        put(body, offset, asm(fragments[name], PIC + offset), limit)
    cfg = bytearray(struct.pack("<8I4H", 0x5247365A, 1, 0x03800600, 0, 8, 0, 0, 0, 3, 3, 0, 0))
    struct.pack_into("<I", cfg, 20, binascii.crc_hqx(cfg, 0))
    put(body, 0x500, cfg, 0x600)
    struct.pack_into("<I", body, 0x8E4, grid.GRID_PAIR)
    put(body, 0x900, crop, 0x1D34)
    struct.pack_into(
        "<13I",
        body,
        0x1EB4,
        0x31584947,
        grid.GRID_PAIR,
        9,
        0x1400,
        *(api[name] for name in grid.NAMES),
    )
    struct.pack_into("<II", body, 0x1EE8, 0x3247584E, api["guide_submit"])
    for offset, code in parts.items():
        put(body, offset, code, len(body))
    result = {}
    for lang in ("cn", "en"):
        put(body, 0x1D34, grid.locale_block(lang), 0x1EB4)
        result[lang] = packet(body)
    return result
