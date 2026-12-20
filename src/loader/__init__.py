"""Fixed-address Z6 loader. Emit only the final, CRC-checked update."""

import binascii
import struct

import battery
import wifi
from common import asm, bridge_asm, require, source
from common import sections as read_sections

from . import split, tables

BASE = 0x10020000
PAD = 0x10D30840


def build(stock, work):
    image = bytearray(stock)

    def write(address, data):
        pos = address - BASE
        require(0 <= pos < pos + len(data) <= len(image) - 2, "Section outside EG")
        image[pos : pos + len(data)] = data

    # Later stages fill unused space in fixed stubs and replace specific sites.
    units = {}
    for path, name, address, length, mode, *skip in source("loader/layout.json"):
        if path not in units:
            units[path] = read_sections(path)
        address = int(address, 16)
        assemble = bridge_asm if mode == "bridge" else asm
        code = assemble(units[path][name], address)
        require(len(code) == length, "Section layout changed: " + name)
        start = skip[0] if skip else 0
        write(address + start, code[start:])

    data = source("loader/data.json")
    sound = bytes.fromhex("".join(data["startup"]["frames"]))
    require(len(sound) == 0x57C, "Unexpected startup sound length")
    write(0x1002EA00, sound)
    for name, address, size in (
        ("metering_watch_list", 0x1002F514, 224),
        ("property_dependencies", 0x1002F5F4, 196),
    ):
        values = data[name]
        write(address, struct.pack(f"<{size // 4}I", *(int(v, 16) for v in values)))
    tables.install(stock, write)
    bridge = bridge_asm(units["grid/hooks.s"]["guide_submission"], PAD)
    for i in range(4):
        offset = i * 32
        require(struct.unpack_from("<I", bridge, offset)[0] == 0x12345670 + i, "Guide layout")
        write(PAD + offset + 4, bridge[offset + 4 : offset + 32])
    for pc in (0x10353318, 0x10353360):
        write(pc, asm("bl 0x10d30844", pc))

    _, sections = split.compile_loader(work, 10006)
    for name, start, end in split.SECTIONS:
        write(start, sections[name])
    for name, code in battery.compile_boot(work):
        start, end = battery.SECTIONS[name]
        require(0 < len(code) <= end - start, "Battery loader section overflow: " + name)
        write(start, code)
    for addr, kind, replacement in source("loader/sites.json"):
        address = int(addr, 16)
        write(address, asm(replacement, address) if kind == "thumb" else bytes.fromhex(replacement))

    require(image[0xEA00:0xEF7C] == sound, "Overlapping startup audio")
    require(
        image[0x113B632 : 0x113B632 + 0x8F3] == stock[0xD0FF58 : 0xD0FF58 + 0x8F3],
        "Invalid paired-device menu style table",
    )
    struct.pack_into(">H", image, len(image) - 2, binascii.crc_hqx(image[:-2], 0))
    english = bytes(image)
    return {"en": english, "cn": wifi.compose(stock, english)}
