"""Build-only byte LZ with short-distance matches and long zero runs."""

import struct


def compress(data):
    out = bytearray()
    literal = bytearray()
    positions = {}
    i = 0

    def flush():
        if literal:
            out.append(len(literal))
            out.extend(literal)
            literal.clear()

    while i < len(data):
        key = data[i : i + 3]
        best = 0
        distance = 0
        score = 0
        for p in reversed(positions.get(key, [])[-96:]):
            d = i - p
            if d > 65535:
                continue
            n = 3
            while n < len(data) - i and data[i + n] == data[i + n - d]:
                n += 1
            options = [(min(n, 66), 2 if d <= 256 else 3), (n, 5)]
            for length, cost in options:
                if length - cost > score:
                    best = length
                    distance = d
                    score = length - cost
        if score > 0:
            flush()
            if best > 66:
                out.append(0)
                out.extend(best.to_bytes(2, "little"))
                out.extend(distance.to_bytes(2, "little"))
            elif distance <= 256:
                out.extend((0x80 + best - 3, distance - 1))
            else:
                out.append(0xC0 + best - 3)
                out.extend(distance.to_bytes(2, "little"))
            count = best
        else:
            literal.append(data[i])
            count = 1
            if len(literal) == 127:
                flush()
        for j in range(count):
            k = data[i + j : i + j + 3]
            positions.setdefault(k, []).append(i + j)
        i += count
    flush()
    return bytes(out)


def decompress(src, size):
    out = bytearray()
    p = 0
    while len(out) < size:
        t = src[p]
        p += 1
        if t == 0:
            n = int.from_bytes(src[p : p + 2], "little")
            d = int.from_bytes(src[p + 2 : p + 4], "little")
            p += 4
            assert n > 66 and 0 < d <= len(out)
            for _ in range(n):
                out.append(out[-d])
        elif t < 128:
            out.extend(src[p : p + t])
            p += t
        else:
            n = (t & 63) + 3
            if t < 192:
                d = src[p] + 1
                p += 1
            else:
                d = int.from_bytes(src[p : p + 2], "little")
                p += 2
            assert 0 < d <= len(out)
            for _ in range(n):
                out.append(out[-d])
        assert len(out) <= size
    assert p == len(src)
    return bytes(out)


UI_BYTES = 6528


def encode(raw, relocs):
    compressed = compress(raw)
    assert decompress(compressed, UI_BYTES) == raw
    encoded = bytearray()
    before = 0
    for at in sorted(relocs):
        assert at % 4 == 0 and at > before
        delta = (at - before) // 4
        before = at
        encoded.extend(bytes([delta]) if delta < 255 else b"\xff" + struct.pack("<H", delta))
    return (
        struct.pack(
            "<IIHHI",
            0x534C554D,
            UI_BYTES,
            len(compressed),
            len(relocs),
            16 + len(compressed) + len(encoded),
        )
        + compressed
        + encoded
    )
