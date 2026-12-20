"""Reconstruct the extended Tv, font, PTP and fallback tables from stock."""

import struct

from slow import SLOTS


def install(stock, write):
    def rows(fmt, values):
        return b"".join(struct.pack("<" + fmt, *row) for row in values)

    write(
        0x10D31000,
        rows("ii", [(tv, 2) for _, tv, _ in reversed(SLOTS)])
        + stock[0x14AEF28 : 0x14AEF28 + 109 * 8]
        + struct.pack("<II", 119, 0x10D31000),
    )
    write(
        0x10D31400,
        stock[0x1451A0C : 0x1451A0C + 109 * 8]
        + rows("iI", [(tv, index) for _, tv, index in SLOTS]),
    )
    labels, pointers = bytearray(), {}
    for seconds, _, index in SLOTS:
        pointers[index] = 0x10D31E40 + len(labels)
        labels.extend(f'{seconds}"\0'.encode("ascii"))
    write(0x10D31E40, labels)
    write(
        0x10D31800,
        stock[0x637B80 : 0x637B80 + 67 * 4] + rows("I", [(pointers[i],) for i in range(67, 77)]),
    )
    for address in (0x10D31940, 0x10D31BC0):
        write(
            address,
            stock[0x633810 : 0x633810 + 67 * 8] + rows("II", [(i, 21) for i in range(67, 77)]),
        )
    write(0x10D31F00, rows("iII", [(tv, index, seconds) for seconds, tv, index in SLOTS]))
    write(
        0x1002EF80,
        stock[0x1532158 : 0x1532158 + 109 * 12]
        + rows("hHIHH", [(tv, 0, seconds * 10000, 1, seconds) for seconds, tv, _ in SLOTS]),
    )
    write(
        0x10D32440,
        rows(
            "7I",
            [
                (
                    op,
                    int(op == 0x95E9),
                    0,
                    0x102E9DBB if op == 0x95EA else 0,
                    0x10D49EE1,
                    0x10D49EE5,
                    0,
                )
                for op in (0x95E8, 0x95E9, 0x95EA)
            ],
        ),
    )
    fallback = {
        14: 0xE539,
        15: 0xE521,
        16: 0xE529,
        19: 0xE551,
        20: 0xE555,
        61: 0xE559,
        62: 0xE53D,
        69: 0xE55D,
    }
    write(0x1002E6D0, rows("I", [(0x10020000 + fallback.get(i, 0xE565),) for i in range(81)]))
    write(0x1002E818, b"A:\0\0MEOWAUTO")
    for address, name in (
        (0x1002E99C, "Z6S10006.BIN"),
        (0x1002E9B0, "Shuttersound.bin"),
        (0x1002E9C4, "CardIO.bin"),
        (0x1002E9D4, "CARDIOBK.BIN"),
        (0x1002F6D8, "Slowshutter.bin"),
        (0x1002F6F8, "SLOWCFG.BIN"),
    ):
        write(address, ("A:\\" + name + "\0").encode("ascii"))
    # Rehome the full UI style table including paired-device menu entries.
    for language in (0, 25):
        write(0x112C2B28 + 4 * language, struct.pack("<I", 0x111CB0D6))
    write(0x1115B632, stock[0xD0FF58 : 0xD0FF58 + 0x8F3])
    write(0x103FCAA0, struct.pack("<I", 0x1115B632))
