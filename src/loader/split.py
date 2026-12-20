"""Mount ABI used by the public loader. No USB transfer module is packaged."""

import subprocess
from pathlib import Path

ARM_FLAGS = (
    "-mcpu=cortex-a9",
    "-mthumb",
    "-mrestrict-it",
    "-Os",
    "-fpie",
    "-ffreestanding",
    "-fno-builtin",
    "-fno-jump-tables",
    "-fno-unwind-tables",
    "-Wall",
    "-Wextra",
    "-Werror",
)


def tool(*command):
    return subprocess.check_output(command, text=True)


SOURCE = Path(__file__).with_name("split_loader.c")
OWNER = 0x10D324A0

# These ranges are unused padding in both the published and official C3.80
# images. The old numeric fallback used the 0x10D32B40 reservation.
SECTIONS = (
    ("common", 0x10D32024, 0x10D32080),
    ("header", 0x10D32A98, 0x10D32B00),
    ("validate", 0x10D32874, 0x10D32900),
    ("read_exact", 0x10D32134, 0x10D32180),
    ("read_mount", 0x10D32B40, 0x10D32C1C),
    ("sync", 0x10D3237C, 0x10D32400),
    ("owner", OWNER, 0x10D32500),
    ("boot", 0x10D31F78, 0x10D32000),
)
ENTRIES = {"cardio_owner": OWNER, "cardio_boot": 0x10D31F78}


def compile_loader(work, slot):
    if not 1 <= slot <= 99999:
        raise ValueError("CardIO slot outside the five-digit migration seed range")
    work.mkdir(parents=True, exist_ok=True)
    obj, script, image = (work / f"split_loader.{suffix}" for suffix in ("o", "ld", "elf"))
    tool(
        "arm-none-eabi-gcc",
        *(flag for flag in ARM_FLAGS if flag != "-fpie"),
        f"-DCARDIO_SLOT={slot}",
        "-fno-ipa-icf",
        "-c",
        SOURCE,
        "-o",
        obj,
    )
    linker = [
        "SECTIONS {",
        *[
            f".split_{section} {start:#x} : {{ *(.split_{section}) }}"
            for section, start, _ in SECTIONS
        ],
        ".unexpected : { *(.text*) *(.rodata*) *(.data*) *(.bss*) *(.got*) }",
        'ASSERT(SIZEOF(.unexpected) == 0, "unassigned CardIO loader section")',
        "/DISCARD/ : { *(.ARM.exidx*) *(.ARM.attributes*) *(.comment*) }",
        "}",
    ]
    script.write_text("\n".join(linker), encoding="ascii")
    tool("arm-none-eabi-ld", "--no-undefined", "-T", script, obj, "-o", image)
    if "There are no relocations" not in tool("arm-none-eabi-readelf", "-r", image):
        raise ValueError("Unexpected CardIO loader relocation")
    entries = {}
    for line in tool("arm-none-eabi-nm", "--defined-only", image).splitlines():
        columns = line.split()
        if len(columns) == 3 and columns[2] in ENTRIES:
            entries[columns[2]] = int(columns[0], 16)
    if entries != ENTRIES:
        raise ValueError(f"CardIO loader ABI address mismatch: {entries!r}")
    code = {}
    for section, start, end in SECTIONS:
        raw = work / f"split_loader_{section}.bin"
        tool(
            "arm-none-eabi-objcopy",
            "-O",
            "binary",
            "--only-section",
            f".split_{section}",
            image,
            raw,
        )
        data = raw.read_bytes()
        if not data or len(data) > end - start:
            raise ValueError(f"CardIO loader {section} exceeds its ROM allocation: {len(data)}")
        code[section] = data
    return entries, code
