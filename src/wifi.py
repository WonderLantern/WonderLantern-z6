"""Chinese loader variant and eight-byte opt-in card record."""

import binascii
import struct

from common import asm

BASE, TABLE = 0x10020000, 0x11473124
NAME = "WiFi5G.BIN"
VALID = (*range(1, 11), *range(14, 26))
REQUEST = struct.pack("<4si", b"US\0\0", -1)
ACTIVE, ATTEMPTED = 72, 76

# Use tails of existing extension reservations. The menu fix already rehomed
# the stock style table (including its overlap with the sound/slow stubs).
AREAS = {
    "boot": (0x10D32064, 0x10D32080),
    "mount": (0x10D322CA, 0x10D32300),
    "load": (0x10D320C8, 0x10D32100),
    "seek_end": (0x1002FDC4, 0x1002FDF0),
    "seek_start": (0x10D32AE0, 0x10D32B00),
    "filter": (0x10D308C4, 0x10D308E0),
    "apply": (0x1002E97E, 0x1002E99C),
    "validate_request": (0x10D30FE0, 0x10D31000),
    "path": (0x1002E9E4, 0x1002EA00),
}


def sections():
    addr = {name: hex(start) for name, (start, _) in AREAS.items()}
    yield (
        "boot",
        f"""
        push {{r4,lr}}
        bl 0x10d32238
        mov r4,r0
        bl {addr["mount"]}
        mov r0,r4
        pop {{r4,pc}}
    """,
    )
    # As with BATDISP, the card-ready task owns mounting. A generation
    # change during I/O kills the publication, and one attempt is made per epoch.
    yield (
        "mount",
        f"""
        push {{r4-r6,lr}}
        bl 0x10d32024
        cbz r0, done
        mov r4,r0
        ldr r1,[r4,#{ACTIVE}]
        cbnz r1, done
        ldr r5,[r4,#24]
        orr r6,r5,#0x80000000
        ldr r1,[r4,#{ATTEMPTED}]
        cmp r1,r6
        beq done
        str r6,[r4,#{ATTEMPTED}]
        bl {addr["load"]}
        cbz r0, done
        bl 0x10d32024
        cmp r0,r4
        bne done
        ldr r1,[r0,#24]
        cmp r1,r5
        bne done
        movs r1,#1
        str r1,[r0,#{ACTIVE}]
    done:
        pop {{r4-r6,pc}}
    """,
    )
    yield (
        "load",
        f"""
        push {{r4-r6,lr}}
        sub sp,#8
        movw r0,#{AREAS["path"][0] & 0xFFFF}
        movt r0,#{AREAS["path"][0] >> 16}
        movs r1,#0
        movs r2,#32
        bl 0x1027db32
        cmp r0,#0
        bmi fail
        mov r4,r0
        mov r1,sp
        bl {addr["seek_end"]}
        mov r5,r0
        mov r0,r4
        bl 0x1027db5c
        cbnz r0, fail
        mov r0,r5
        b done
    fail:
        movs r0,#0
    done:
        add sp,#8
        pop {{r4-r6,pc}}
    """,
    )
    yield (
        "seek_end",
        f"""
        push {{r4-r6,lr}}
        mov r4,r0
        mov r5,r1
        movs r0,#0
        str r0,[r5]
        mov r0,r4
        movs r1,#0
        movs r2,#2
        mov r3,r5
        bl 0x1027dc06
        cmp r0,#1
        bne fail
        ldr r0,[r5]
        cmp r0,#8
        bne fail
        b.w {addr["seek_start"]}
    fail:
        movs r0,#0
        pop {{r4-r6,pc}}
    """,
    )
    yield (
        "seek_start",
        f"""
        mov r0,r4
        movs r1,#0
        movs r2,#0
        mov r3,r5
        bl 0x1027dc06
        cmp r0,#1
        bne fail
        ldr r0,[r5]
        cbnz r0, fail
        mov r0,r4
        mov r1,r5
        b.w {addr["validate_request"]}
    fail:
        movs r0,#0
        pop {{r4-r6,pc}}
    """,
    )
    # Reproduce the original store, then apply the override to a stock AA
    # result only. Reserved slots have zero country, and the unset case
    # already selected slot 7. The index word remains untouched.
    yield (
        "filter",
        f"""
        stm.w r4,{{r1,r2,r3}}
        movw r2,#0x4141
        cmp r1,r2
        bne done
        b.w {addr["apply"]}
    done:
        pop {{r4,pc}}
    """,
    )
    yield (
        "apply",
        f"""
        push {{r0,r1}}
        bl 0x10d32024
        cbz r0, done
        ldr r0,[r0,#{ACTIVE}]
        cbz r0, done
        movw r1,#0x5355
        mov.w r2,#-1
        strd r1,r2,[r4]
    done:
        pop {{r0,r1,r4,pc}}
    """,
    )
    yield (
        "validate_request",
        """
        movs r2,#8
        bl 0x10d32134
        cbz r0, fail
        ldm r5!,{r1,r2}
        movw r3,#0x5355
        cmp r1,r3
        bne fail
        adds r2,#1
        bne fail
        pop {r4-r6,pc}
    fail:
        movs r0,#0
        pop {r4-r6,pc}
    """,
    )


def compose(stock, parent):
    table = slice(TABLE - BASE, TABLE - BASE + 34 * 12)
    image = bytearray(parent)
    patches = []

    def patch(address, before, after, description):
        start = address - BASE
        end = start + len(after)
        if len(before) != len(after) or bytes(image[start:end]) != before:
            raise ValueError(f"Unexpected bytes for {description} at {address:#x}")
        if any(start < row["offset"] + row["size"] and row["offset"] < end for row in patches):
            raise ValueError(f"Overlapping patch for {description}")
        image[start:end] = after
        patches.append(
            {"name": description, "va": hex(address), "offset": start, "size": len(after)}
        )

    for name, source in sections():
        start, limit = AREAS[name]
        code = asm(source, start)
        if not code or len(code) > limit - start:
            raise ValueError(f"{name} uses {len(code)} bytes, reserved {limit - start}")
        patch(start, bytes(len(code)), code, name)
    path = f"A:\\{NAME}\0".encode("ascii")
    patch(AREAS["path"][0], bytes(len(path)), path, "card filename")
    patch(
        0x1002E080,
        bytes.fromhex("4820"),
        bytes.fromhex("5020"),
        "extend mount descriptor to 80 bytes",
    )
    patch(
        0x1002E0AC, bytes.fromhex("1222"), bytes.fromhex("1422"), "zero both new descriptor fields"
    )
    patch(
        0x10D49A8E,
        asm("bl 0x10d32238", 0x10D49A8E),
        asm(f"bl {AREAS['boot'][0]:#x}", 0x10D49A8E),
        "card ready",
    )
    patch(
        0x101F6368,
        bytes.fromhex("84e80e00"),
        asm(f"b.w {AREAS['filter'][0]:#x}", 0x101F6368),
        "profile result",
    )
    patch(
        BASE + len(image) - 2,
        parent[-2:],
        struct.pack(">H", binascii.crc_hqx(image[:-2], 0)),
        "CRC",
    )

    if image[0xEA00:0xEF7C] != parent[0xEA00:0xEF7C] or image[table] != parent[table]:
        raise ValueError("Startup audio or original Wi-Fi table changed")
    if binascii.crc_hqx(image, 0):
        raise ValueError("Generated image CRC failed")
    return bytes(image)
