"""Position independent menu, crop engine and localized overlay."""

import struct
import subprocess
from pathlib import Path

from common import asm

from . import resources

SOURCE = Path(__file__).resolve().parent
HOST_ENSURE_LOCKED = 0x10D30840
HOST_GET_GRID_OWNER = 0x10D49F80
HOST_REGISTER_GRID_LOCKED = 0x10D49FA0
GRID_PAIR = 0x45564E47
BODY_SIZE = 0x4000
NAMES = [
    "menu_init",
    "grid_getnode",
    "grid_text",
    "grid_boot",
    "native_count",
    "aspect_geometry",
    "view_mask_submit",
    "nef_probe",
    "grid_request",
]
TEXT = {"cn": ("复合斜线", "O形斜线", "三等分斜线"), "en": ("Mix X", "Circle", "3x3 X")}


def tool(name, *args):
    result = subprocess.run([name, *map(str, args)], capture_output=True, text=True, check=False)
    if result.returncode:
        raise RuntimeError(result.stderr)
    return result.stdout


def read_symbols(elf, base=0):
    assert not tool("arm-none-eabi-nm", "-u", elf).strip()
    symbols = {}
    for line in tool("arm-none-eabi-nm", "-n", elf).splitlines():
        fields = line.split()
        if len(fields) == 3 and fields[1].lower() == "t":
            symbols[fields[2]] = int(fields[0], 16) - base
    return symbols


def compile_crop(out, base):
    out.mkdir(exist_ok=False)
    (out / "crop.ld").write_text(
        f"SECTIONS {{ .text {base} : SUBALIGN(4) {{ *(.entry) *(.text*) *(.rodata*) }} /DISCARD/ : {{ *(.ARM.exidx*) *(.ARM.extab*) *(.comment*) }} }}"
    )
    tool(
        "arm-none-eabi-gcc",
        "-mthumb",
        "-march=armv7-a",
        "-mfloat-abi=soft",
        "-Os",
        "-fpie",
        "-ffreestanding",
        "-fno-builtin",
        "-fno-unwind-tables",
        "-fno-asynchronous-unwind-tables",
        "-fstack-usage",
        "-nostdlib",
        "-Wall",
        "-Wextra",
        "-Werror",
        "-Wno-misleading-indentation",
        SOURCE / "crop/crop_core.c",
        "-Wl,-T," + str(out / "crop.ld"),
        "-o",
        out / "crop.elf",
        "-lgcc",
    )
    symbols = read_symbols(out / "crop.elf")
    assert symbols["crop_capture"] == base
    tool("arm-none-eabi-objcopy", "-O", "binary", out / "crop.elf", out / "crop.raw")
    blob = (out / "crop.raw").read_bytes()
    blob += bytes(len(blob) & 1)
    assert len(blob) + 0x900 <= 8192
    return blob, symbols


def compile_overlay(out, base, rom, stock, crop_symbols):
    out.mkdir(exist_ok=False)
    resources.header(out, stock)
    # Reuse the immutable crop engine's existing unsigned division helper.
    # No second libgcc copy, no change to arithmetic or processor requirements.
    divide = 0x900 + crop_symbols["__aeabi_uidiv"] - crop_symbols["crop_capture"]
    # A typed Thumb veneer preserves instruction state. An absolute linker
    # alias alone is NOTYPE and can cause ld to emit BLX into Thumb libgcc.
    (out / "module.ld").write_text(f"""SECTIONS {{
 .self {base + 0x1F00:#x} : {{ *(.grid_self) }}
 .grid_text {base + 0x1F10:#x} : {{ *(.grid_text) }}
 .division {base + 0x1F80:#x} : {{ *(.grid_division) *(.guide_aux) }}
 .code {base + 0x2000:#x} : SUBALIGN(4) {{ *(.text*) . = 0xc5c; *(.guide_entry) *(.guide_tail) *(.rodata*) *(.menu*) *(.locale) *(.probe*) *(.pref_*) }}
 /DISCARD/ : {{ *(.ARM.exidx*) *(.ARM.extab*) *(.comment*) }} }}""")
    veneer = asm(f"b.w {base + divide}", base + 0x1F80)
    (out / "self.s").write_text(
        """.syntax unified
 .thumb
 .section .grid_self,"ax",%progbits
 .global grid_self
 .thumb_func
 grid_self:
 mov r0,pc
 subw r0,r0,#0xf04
 sub.w r0,r0,#0x1000
 bx lr
 .section .grid_division,"ax",%progbits
 .global __aeabi_uidiv
 .thumb_func
 __aeabi_uidiv:
 """
        + ".byte "
        + ",".join(map(str, veneer))
        + "\n"
    )
    flags = [
        "-mthumb",
        "-march=armv7-a",
        "-mfloat-abi=soft",
        "-Oz",
        "-fpie",
        "-ffreestanding",
        "-fno-builtin",
        "-fno-unwind-tables",
        "-fno-asynchronous-unwind-tables",
        "-nostdlib",
        "-Wall",
        "-Wextra",
        "-Werror",
        "-I" + str(out),
        "-I" + str(SOURCE / "menu"),
    ]
    defines = {
        "LOOKUP_ADDRESS": rom["LOOKUP"] | 1,
        "BOOTSTRAP_ADDRESS": rom["LOADER"] | 1,
        "CRC_ADDRESS": 0x1002E499,
        "COREPATH_ADDRESS": rom["PATH"],
        "CONFIGPATH_ADDRESS": rom["MEMPATH"],
        "STATUSPATH_ADDRESS": rom["STATUSPATH"],
        "HOST_GET_GRID_OWNER": HOST_GET_GRID_OWNER | 1,
        "HOST_ENSURE_LOCKED": HOST_ENSURE_LOCKED | 1,
        "HOST_REGISTER_GRID_LOCKED": HOST_REGISTER_GRID_LOCKED | 1,
        "GRID_PAIR": GRID_PAIR,
    }
    flags += [f"-D{k}={v}" for k, v in defines.items()]
    tool(
        "arm-none-eabi-gcc",
        *flags,
        SOURCE / "menu/native_menu.c",
        out / "self.s",
        "-Wl,-T," + str(out / "module.ld"),
        "-o",
        out / "module.elf",
    )
    symbols = read_symbols(out / "module.elf", base)
    parts = {}
    for name, offset, limit in [
        ("self", 0x1F00, 0x10),
        ("grid_text", 0x1F10, 0x70),
        ("division", 0x1F80, 0x80),
        ("code", 0x2000, BODY_SIZE - 0x2000),
    ]:
        p = out / (name + ".raw")
        tool("arm-none-eabi-objcopy", "-O", "binary", "-j", "." + name, out / "module.elf", p)
        blob = p.read_bytes()
        assert len(blob) <= limit, (name, len(blob), limit)
        parts[offset] = blob
    return parts, symbols


OFFSET = 0x1D34
SIZE = 384
MAGIC = 0x334C474E


def locale_block(language):
    resources.configure(language)
    raw = bytearray(SIZE)
    struct.pack_into("<4I", raw, 0, MAGIC, int(language == "en"), SIZE, 0)
    pos = 96
    for i in range(20):
        label = TEXT[language][i - 12] if 12 <= i <= 14 else resources.label_text(i)
        data = label.encode("utf-16le")
        if i in (5, 6, 18, 19):
            off = 320 + {5: 0, 6: 16, 18: 32, 19: 48}[i]
            assert len(data) + 2 <= 16
        else:
            off = pos
            pos = (pos + len(data) + 5) & ~3
            assert pos <= 320
        struct.pack_into("<HH", raw, 16 + i * 4, off, len(data))
        raw[off : off + len(data) + 2] = data + b"\0\0"
    assert len(raw) == SIZE
    return bytes(raw)
