"""Build rear battery indicator and fixed-address loader sections."""

import binascii
import struct
import subprocess
from pathlib import Path

HERE = Path(__file__).resolve().parent
ENTRY = 0x40
BODY_SIZE = 0x4000
BODY_MAGIC = 0x33445242
SECTIONS = {
    "size": (0x10D313C0, 0x10D31400),
    "format": (0x10D321B4, 0x10D32200),
    "header": (0x1002F76C, 0x1002F7C0),
    "body": (0x10D32938, 0x10D32980),
    "load": (0x10D31E70, 0x10D31F00),
    "activate": (0x1002FFA8, 0x10030000),
    # Tail padding after the slow rational helper, CardIO owner and read_exact.
    # The zeroes starting at 0x1002EA00 belong to the startup decoder.
    "boot": (0x10D32238, 0x10D32280),
    "publish": (0x10D324BC, 0x10D32500),
    "current": (0x10D32160, 0x10D32180),
    "dispatch": (0x10D329AC, 0x10D329D8),
    "path": (0x10D329D8, 0x10D32A00),
}
FLAGS = (
    "-mcpu=cortex-a9",
    "-mthumb",
    "-ffreestanding",
    "-fno-unwind-tables",
    "-fno-asynchronous-unwind-tables",
)


def tool(program, *args):
    return subprocess.run(
        [f"arm-none-eabi-{program}", *map(str, args)], check=True, capture_output=True, text=True
    ).stdout


def compile_boot(work):
    obj, linker, elf = (work / f"boot.{suffix}" for suffix in ("o", "ld", "elf"))
    tool("gcc", *FLAGS, "-Os", "-fno-ipa-icf", "-c", HERE / "boot.c", "-o", obj)
    linker.write_text(
        "\n".join(
            [
                "SECTIONS {",
                *(
                    f".battery_{name} {start:#x} : {{ *(.battery_{name}) }}"
                    for name, (start, _) in SECTIONS.items()
                ),
                ".unexpected : { *(.text*) *(.rodata*) *(.data*) *(.bss*) *(.got*) }",
                'ASSERT(SIZEOF(.unexpected) == 0, "Unassigned BATDISP loader data")',
                "/DISCARD/ : { *(.ARM.exidx*) *(.ARM.attributes*) *(.comment*) }",
                "}",
            ]
        ),
        encoding="ascii",
    )
    tool("ld", "--no-undefined", "-T", linker, "-o", elf, obj)
    for name in SECTIONS:
        section = f".battery_{name}"
        raw = work / f"{name}.bin"
        tool("objcopy", "-O", "binary", "-j", section, elf, raw)
        yield name, raw.read_bytes()


def compile_module(work):
    linker, elf, raw = (work / f"module.{ext}" for ext in ("ld", "elf", "bin"))
    linker.write_text(
        f"""SECTIONS {{
       . = {ENTRY:#x};
       .module : {{ *(.text.start) *(.text.entry) *(.text*) *(.rodata*) *(.module_data*) }}
       .unexpected : {{ *(.data*) *(.bss*) *(.got*) }}
       ASSERT(SIZEOF(.unexpected) == 0, "BATDISP must be position independent")
       /DISCARD/ : {{ *(.ARM.exidx*) *(.comment*) *(.ARM.attributes*) }}
    }}""",
        encoding="ascii",
    )
    tool(
        "gcc",
        *FLAGS,
        "-O2",
        "-fpie",
        "-nostdlib",
        f"-Wl,-T,{linker}",
        "-Wl,-e,battery_start",
        HERE / "module.c",
        HERE / "render.c",
        "-o",
        elf,
    )
    if "There are no relocations" not in tool("readelf", "-r", elf):
        raise ValueError("Unexpected BATDISP module relocations")
    tool("objcopy", "-O", "binary", "-j", ".module", elf, raw)
    code = raw.read_bytes()
    if not 0 < len(code) <= BODY_SIZE - ENTRY:
        raise ValueError("BATDISP body does not fit the mount")
    body = bytearray(BODY_SIZE)
    struct.pack_into("<I", body, 0, BODY_MAGIC)
    body[ENTRY : ENTRY + len(code)] = code
    packet = (
        bytearray(struct.pack("<8I", 0x4352365A, 2, 0x03800600, ENTRY, BODY_SIZE, 0, 0, 0)) + body
    )
    struct.pack_into("<I", packet, 20, binascii.crc_hqx(packet, 0))
    return packet, len(code)
