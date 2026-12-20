import binascii
import json
import re
import struct

from firmware import ROOT, require
from keystone import KS_ARCH_ARM, KS_MODE_THUMB, Ks


def text(path):
    return (ROOT / path).read_text(encoding="utf-8")


def source(path):
    return json.loads(text(path))


def asm(source, address):
    return bytes(Ks(KS_ARCH_ARM, KS_MODE_THUMB).asm(source, addr=address)[0])


def packet(body):
    header = struct.pack("<8I", 0x4352365A, 2, 0x03800600, 0, len(body), 0, 0, 0)
    data = bytearray(header + body)
    struct.pack_into("<I", data, 20, binascii.crc_hqx(data, 0))
    return bytes(data)


def bridge_asm(source, address):
    # Force conditional branches wide so label relaxation cannot perturb PCs.
    source = re.sub(r"(?m)^(b(?:eq|ne|lo|hi|hs|ls|pl|mi|ge|lt|gt|le))(?:\.w)? ", r"\1.w ", source)
    source = re.sub(r"(?m)^b ", "b.w ", source)
    # Keystone can encode absolute branches using pre-relaxation instruction
    # offsets in large mixed-width sources. Resolve actual instruction labels,
    # then encode each absolute branch at its final PC independently.
    targets = []

    def absolute(match):
        name = f"ABS_SITE_{len(targets)}"
        targets.append((name, match[1], int(match[2], 0)))
        return name + ":\n" + match[0]

    source = re.sub(r"(?m)^(bl|blx|b.w) (0x[0-9a-fA-F]+|\d+)$", absolute, source)
    k = Ks(KS_ARCH_ARM, KS_MODE_THUMB)
    if not targets:
        return bytes(k.asm(source, addr=address)[0])
    source += "\nABS_CODE_END:\n.balign 4\n.word ABS_CODE_END\n" + "\n".join(
        ".word " + x[0] for x in targets
    )
    data = bytes(k.asm(source, addr=address)[0])
    labels = struct.unpack_from(
        "<" + str(len(targets) + 1) + "I", data, len(data) - 4 * (len(targets) + 1)
    )
    code = bytearray(data[: labels[0] - address])
    for (_, op, target), site in zip(targets, labels[1:]):
        encoded = bytes(k.asm(f"{op} {target}", addr=site)[0])
        assert len(encoded) == 4
        code[site - address : site - address + 4] = encoded
    return bytes(code)


def sections(path):
    """Read independent Thumb fragments. Labels are local to each section."""
    parts = re.split(r"(?m)^\.section \.text\.(\w+)\n", text(path))
    require(not parts[0].strip() and len(parts) > 1, f"Invalid assembly file: {path}")
    blocks = {}
    for name, body in zip(parts[1::2], parts[2::2]):
        require(name not in blocks and body.strip(), f"Invalid section {path}: {name}")
        blocks[name] = body.rstrip() + "\n"
    return blocks


def menu(records, size, stock):
    """Sparse menu layout. Hex strings contain literals, pairs copy EG fields."""
    data = bytearray(size)
    end = 0
    for key, item in records.items():
        offset = int(key, 16)
        if isinstance(item, str):
            chunk = bytes.fromhex(item)
        else:
            start, count = int(item[0], 16), item[1]
            chunk = stock[start : start + count]
            require(len(chunk) == count, "Incomplete menu reference")
        require(end <= offset and offset + len(chunk) <= size, "Invalid menu layout")
        end = offset + len(chunk)
        data[offset:end] = chunk
    return data


def localize(path, raw, address, lang, assemble=asm, resources=None):
    expanded = text(path).replace("@MENU@", ".byte " + ",".join(map(str, raw)))
    expanded = expanded.replace("@TEXT_STYLE@", sections("text_style.s")[lang].rstrip())
    for marker, payload in (resources or {}).items():
        require(expanded.count(marker) == 1, f"Missing or duplicate resource: {marker}")
        expanded = expanded.replace(marker, ".byte " + ",".join(map(str, payload)))
    code = assemble(expanded, address)
    require(code == assemble(expanded, 0xCA000040), "Menu code is not position independent")
    return code


def put(body, offset, code, stop):
    require(
        0 <= offset < offset + len(code) <= stop <= len(body), f"Invalid section at {offset:#x}"
    )
    body[offset : offset + len(code)] = code
