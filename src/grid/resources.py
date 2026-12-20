import struct

BYTES = 0x840
BASE = 0x10020000


def template(raw, owner, select, ready, on, off):
    NODE = 0x560
    MAGIC = 0x4D55494F
    SETTINGS = 0x7E0
    TABLE = 0x7A4

    def read(p, n):
        return raw[(0x1E74DD4 + p - 0xC1800000 if 0xC1800000 <= p < 0xC1901400 else p - BASE) :][:n]

    def word(b, n=0):
        return struct.unpack_from("<I", b, n)[0]

    buf = bytearray(BYTES)

    def put(n, v):
        struct.pack_into("<I", buf, n, v)

    def event(n, action, target):
        entries = (
            (0x23B, action, 0, target),
            (0x240, action, 0, target),
            (0x238, 0x10407BFB, 0, 0x3A5),
            (0x239, 0x10407C07, 0, 0x3A5),
            (0x23A, 0x10407C13, 0, 0x3A6),
            (0x2B0, 0, 0, 0x3A6),
            (0x255, 0x10407C13, 0x10407C95, 0x3A6),
            (0x2F4, 0, 0, 0x3A5),
        )
        for i, e in enumerate(entries):
            struct.pack_into("<4I", buf, n + i * 16, *e)

    desc = read(0xC1874740, 24)
    buf[:24] = desc
    oldrows = read(word(desc, 12), 1008)
    oldevents = read(word(desc, 16), 144)
    buf[0x20 : 0x20 + 1008] = oldrows
    buf[0x430 : 0x430 + 144] = oldevents
    put(12, owner + 0x20)
    put(16, owner + 0x430)
    struct.pack_into("<HH", buf, 20, 37, 8)
    put(24, MAGIC)
    put(28, BYTES)
    row = bytearray(oldrows[-28:])
    struct.pack_into("<I", row, 0, 0xF100)
    struct.pack_into("<H", row, 24, 0xF100)
    buf[0x410:0x42C] = row
    put(0x4C0, owner + 0x4D0)
    event(0x4D0, 0, 0x3B1)
    native = read(0xC18335A4 + 44 * 0x1E9, 44)
    buf[NODE : NODE + 44] = native
    struct.pack_into("<HH", buf, NODE, 2, 0x3B1)
    put(NODE + 4, 0xC1837C48)
    for n in (8, 12, 20, 24, 28, 32, 36):
        put(NODE + n, 0)
    put(NODE + 16, owner + 0x5A4)
    put(NODE + 40, owner + 0x58C)
    desc = read(word(native, 40), 24)
    buf[0x58C:0x5A4] = desc
    put(0x58C + 8, owner + 0x6F8)
    put(0x58C + 12, owner + 0x5B8)
    put(0x58C + 16, owner + 0x5F0)
    struct.pack_into("<HH", buf, 0x58C + 20, 2, 8)
    struct.pack_into("<5I", buf, 0x5A4, select, 0, 0, ready, 0)
    heading = bytearray(read(word(desc, 8), 128))
    for i in range(4):
        if word(heading, i * 32 + 4) == 1:
            struct.pack_into("<I", heading, i * 32, 0xF100)
    buf[0x6F8:0x778] = heading
    for i, (label, action) in enumerate(((0xF104, on), (0xF105, off))):
        row = bytearray(read(word(desc, 12), 28))
        struct.pack_into("<I", row, 0, label)
        struct.pack_into("<H", row, 24, label)
        buf[0x5B8 + i * 28 : 0x5B8 + (i + 1) * 28] = row
        put(0x5F0 + i * 4, owner + 0x5F8 + i * 128)
        event(0x5F8 + i * 128, action, 0x3A6)
    pos = 0x778
    for index, text in ((0, "Shutter sound"), (4, "On"), (5, "Off")):
        encoded = text.encode("utf-16le")
        buf[pos : pos + len(encoded) + 2] = encoded + b"\0\0"
        put(TABLE + index * 8, owner + pos)
        put(TABLE + index * 8 + 4, len(encoded))
        pos = (pos + len(encoded) + 5) & ~3
    assert pos <= TABLE
    put(SETTINGS, 1)
    return bytes(buf)


SIZE = 0x1400
MAGIC = 0x474D5531
TABLE = 0x680
SETTINGS = 0x1100
NODES = (0x560, 0x800, 0x900)
CN_LABELS = [
    "自定义辅助线",
    "开关",
    "",
    "",
    "选择",
    "开启",
    "关闭",
    "三等分线",
    "21:9",
    "65:25",
    "4:3",
    "2.35:1",
    *map(str, range(6, 11)),
    "裁切并遮挡",
    "开启",
    "关闭",
]
EN_LABELS = [
    "Custom Grid",
    "Switch",
    "",
    "",
    "Select",
    "On",
    "Off",
    "Rule of Thirds",
    "21:9",
    "65:25",
    "4:3",
    "2.35:1",
    *map(str, range(6, 11)),
    "Crop & Mask",
    "On",
    "Off",
]
LANGUAGE = "cn"
LABELS = CN_LABELS


def configure(language):
    global LANGUAGE, LABELS
    assert language in ("cn", "en")
    LANGUAGE = language
    LABELS = CN_LABELS if language == "cn" else EN_LABELS


def label_text(index):
    text = LABELS[index]
    if index in (5, 6, 18, 19):
        return (text.ljust(4) + "   ") if LANGUAGE == "en" else text + "    "
    return text


def status_text(index, active):
    assert index in (5, 6, 18, 19)
    if LANGUAGE == "en":
        return LABELS[index].ljust(4) + ("(*)" if active else "   ")
    return LABELS[index] + ("（当前）" if active else "    ")


CALLBACKS = [
    "menu_on",
    "menu_off",
    "menu_choose",
    "menu_ready",
    "menu_switch_select",
    "menu_slot_select",
    "menu_main_select",
    "menu_crop_on",
    "menu_crop_off",
]


def image(stock, owner, callbacks):
    # Start from the verified original setup list and native type2 node template.
    raw = bytearray(template(stock, owner, 0, 0, 0, 0)) + bytearray(SIZE - BYTES)

    def put(p, v):
        return struct.pack_into("<I", raw, p, v)

    put(24, MAGIC)
    put(28, SIZE)
    node = bytes(raw[0x560:0x58C])
    desc = bytearray(raw[0x58C:0x5A4])
    heading = bytearray(raw[0x6F8:0x778])
    row = bytearray(raw[0x5B8:0x5D4])
    # Preserve title/back, remove duplicate body title as in accepted sound UI.
    heading[32:96] = heading[64:128]
    heading[96:128] = bytes(32)
    # Remove legacy private arena fields; root setup list/last custom row stay.
    raw[0x560:] = bytes(SIZE - 0x560)
    # Native touch confirm261; retain original return2B0 and sentinel.
    for i in range(8):
        event = struct.unpack_from("<4I", raw, 0x4D0 + i * 16)
        if event[0] == 0x2F4:
            struct.pack_into("<4I", raw, 0x4D0 + (i + 1) * 16, *event)
            struct.pack_into("<4I", raw, 0x4D0 + i * 16, 0x261, 0, 0, 0x3B1)
            break
    else:
        raise AssertionError("root entry sentinel")
    desc[4:8] = struct.pack("<I", 0x11445B0C)  # native five-visible-row layout
    event_cursor = 0xC50
    row_cursor = 0xA00
    ptr_cursor = 0xC00

    def events(action, target, touch=True):
        nonlocal event_cursor
        dst = event_cursor
        event_cursor += 144
        seq = (
            (0x23B, action, 0, target),
            (0x240, action, 0, target),
            (0x261, action if touch else 0, 0, target if touch else 0x3A5),
            (0x238, 0x10407BFB, 0, 0x3A5),
            (0x239, 0x10407C07, 0, 0x3A5),
            (0x23A, 0x10407C13, 0, 0x3A6),
            (0x2B0, 0, 0, 0x3A6),
            (0x255, 0x10407C13, 0x10407C95, 0x3A6),
            (0x2F4, 0, 0, 0x3A5),
        )
        for i, e in enumerate(seq):
            struct.pack_into("<4I", raw, dst + i * 16, *e)
        return dst

    main_events = [
        events(callbacks["menu_on"], 0x3A5),
        events(callbacks["menu_off"], 0x3A5),
        events(0, 0x3B3),
        events(0, 0x3B2),
    ]
    switch_events = [
        events(callbacks["menu_crop_on"], 0x3A6),
        events(callbacks["menu_crop_off"], 0x3A6),
    ]
    choose_event = events(callbacks["menu_choose"], 0x3A6)
    assert event_cursor <= 0x1100
    for index, (off, labels, ev, title, select) in enumerate(
        [
            (0x560, [5, 6, 4, 17], main_events, 0, callbacks["menu_main_select"]),
            (0x800, [18, 19], switch_events, 17, callbacks["menu_switch_select"]),
            (
                0x900,
                [7, 12, 13, 14, 8, 9, 10, 11, 15, 16],
                [choose_event] * 10,
                4,
                callbacks["menu_slot_select"],
            ),
        ]
    ):
        raw[off : off + 44] = node
        struct.pack_into("<HH", raw, off, 2, 0x3B1 + index)
        put(off + 4, 0xC18335D0)  # native touch root; 3A6 owns return history
        for f in (8, 12, 20, 24, 28, 32, 36):
            put(off + f, 0)
        d = off + 44
        c = off + 68
        h = off + 88
        put(off + 16, owner + c)
        put(off + 40, owner + d)
        raw[d : d + 24] = desc
        put(d + 8, owner + h)
        put(d + 12, owner + row_cursor)
        put(d + 16, owner + ptr_cursor)
        struct.pack_into("<HH", raw, d + 20, len(labels), 5)
        struct.pack_into("<5I", raw, c, select, 0, 0, callbacks["menu_ready"], 0)
        raw[h : h + 128] = heading
        for i in range(4):
            if struct.unpack_from("<I", raw, h + i * 32 + 4)[0] == 1:
                put(h + i * 32, 0xF100 + title)
        for label, evp in zip(labels, ev):
            raw[row_cursor : row_cursor + 28] = row
            put(row_cursor, 0xF100 + label)
            struct.pack_into("<H", raw, row_cursor + 24, 0xF100 + label)
            put(ptr_cursor, owner + evp)
            row_cursor += 28
            ptr_cursor += 4
    assert row_cursor <= 0xC00 and ptr_cursor <= 0xC50
    # EN strings use only the existing unused gap after TABLE[20], before node2.
    pos = 0x720
    string_end = 0x800
    assert not any(raw[pos:string_end])
    for index, text in enumerate(LABELS):
        if index in (5, 6, 18, 19):
            offset = {5: 0x640, 6: 0x650, 18: 0x660, 19: 0x670}[index]
            encoded = label_text(index).encode("utf-16le")
            assert len(encoded) + 2 <= 16
            raw[offset : offset + len(encoded) + 2] = encoded + b"\0\0"
            put(TABLE + index * 8, owner + offset)
            put(TABLE + index * 8 + 4, len(encoded))
        else:
            encoded = text.encode("utf-16le")
            assert pos + len(encoded) + 2 <= string_end
            raw[pos : pos + len(encoded) + 2] = encoded + b"\0\0"
            put(TABLE + index * 8, owner + pos)
            put(TABLE + index * 8 + 4, len(encoded))
            pos = (pos + len(encoded) + 5) & ~3
    assert pos <= string_end  # no arena growth or overlap with node2/diagnostics
    put(0x63C, int(LANGUAGE == "en"))
    put(SETTINGS, 1)  # default native thirds; slots6..10 are empty
    put(SETTINGS + 4, 1)  # preserve v24 crop+mask default; session-local setting
    # Private identities only. Stock return/history nodes 3A5/3A6 stay intact.
    for off in range(0, len(raw), 2):
        value = struct.unpack_from("<H", raw, off)[0]
        if 0x3B1 <= value <= 0x3B3:
            struct.pack_into("<H", raw, off, value + 3)
        elif 0xF100 <= value <= 0xF113:
            struct.pack_into("<H", raw, off, value + 0x40)
    return bytes(raw)


def header(out, stock):
    # Function pointers use C symbols; internal arena pointers are relative.
    names = CALLBACKS
    base = 0x32008000
    markers = {n: 0xF0000000 + i * 4 for i, n in enumerate(names)}
    language = LANGUAGE
    configure("cn")
    raw = bytearray(image(stock, base, markers))
    configure(language)
    raw[0x640:0x800] = bytes(0x1C0)  # core supplies texts and their stable UI pointers
    raw[0x1140:0x11E0] = bytes(0xA0)
    relocs = []
    callbacks = []
    for p in range(0, SIZE, 4):
        v = struct.unpack_from("<I", raw, p)[0]
        if base <= v < base + SIZE:
            relocs.append(p)
            struct.pack_into("<I", raw, p, v - base)
        if v in markers.values():
            callbacks.append((p, names[list(markers.values()).index(v)]))
            struct.pack_into("<I", raw, p, 0)
    raw[0x20:0x410] = bytes(1008)
    raw[0x430:0x4C0] = bytes(144)
    # Literal runs and copies from already-decoded arena bytes. Native event
    # tails repeat96 bytes; sharing them keeps the same proven ROM reservation.
    # Same decoder/format; choose a minimum-byte sequence instead of greedy
    # literal boundaries. All copies remain backward, nonoverlapping and avoid
    # native stock-copy ranges, whose contents are populated separately.
    n = len(raw)
    cost = [0] * (n + 1)
    steps = [None] * n
    from collections import defaultdict

    occurrences = defaultdict(list)
    for i in range(n - 7):
        occurrences[bytes(raw[i : i + 8])].append(i)
    import bisect

    for pos in range(n - 1, -1, -1):
        if raw[pos] == 0:
            cost[pos] = cost[pos + 1]
            steps[pos] = ("skip", 1, 0)
        else:
            cost[pos] = 10**9
        for length in range(1, min(128, n - pos) + 1):
            value = 4 + length + cost[pos + length]
            if value < cost[pos]:
                cost[pos] = value
                steps[pos] = ("literal", length, 0)
        if pos + 8 > n:
            continue
        candidates = occurrences[bytes(raw[pos : pos + 8])]
        # An all-zero run needs no command at all. Retain copies crossing its
        # end: they may avoid a subsequent literal header.
        if not any(raw[pos : pos + 128]):
            continue
        best = 7
        for prev in candidates[: bisect.bisect_right(candidates, pos - 8)]:
            if 0x20 <= prev < 0x410 or 0x430 <= prev < 0x4C0:
                continue
            length = 8
            while (
                length < 128
                and prev + length < pos
                and pos + length < n
                and raw[prev + length] == raw[pos + length]
            ):
                length += 1
            for start, end in [(0x20, 0x410), (0x430, 0x4C0)]:
                if prev < start:
                    length = min(length, start - prev)
            if length <= best:
                continue
            for size in range(max(8, best + 1), length + 1):
                value = 6 + cost[pos + size]
                if value < cost[pos]:
                    cost[pos] = value
                    steps[pos] = ("copy", size, prev)
            best = length
    packed = bytearray()
    chunks = 0
    pos = 0
    decoded = bytearray(n)
    while pos < n:
        kind, length, source = steps[pos]
        if kind == "literal":
            packed += struct.pack("<HH", pos, length) + raw[pos : pos + length]
            decoded[pos : pos + length] = raw[pos : pos + length]
            chunks += 1
        elif kind == "copy":
            packed += struct.pack("<3H", pos | 0x8000, length, source)
            decoded[pos : pos + length] = decoded[source : source + length]
            chunks += 1
        pos += length
    assert decoded == raw and len(packed) == cost[0]
    decl = "\n".join(f"uint32_t {n}(uint32_t);" for n in names)
    text = (
        "#define GRID_LOCALE_OFFSET 0x1d34\n"
        + decl
        + '\nstatic const uint8_t menu_bytes[] __attribute__((section(".menu")))={'
        + ",".join(map(str, packed))
        + "};\n"
    )
    text += f"#define MENU_CHUNKS {chunks}\n"
    text += (
        'static const uint16_t menu_relocs[] __attribute__((section(".menu_select")))={'
        + ",".join(map(str, relocs))
        + "};\n"
    )
    text += (
        "static void menu_bind(uint8_t *p){\n"
        + "".join(f"*(uint32_t *)(p+{o})=(uintptr_t){n};\n" for o, n in callbacks)
        + "}\n"
    )
    (out / "menu_resource.h").write_text(text)
