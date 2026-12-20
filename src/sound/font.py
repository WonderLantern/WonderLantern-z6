"""Recreate the release's small HIF table from local inputs, in memory."""

import os
import struct
from pathlib import Path

from fontTools.pens.basePen import BasePen
from fontTools.ttLib import TTFont, TTLibError

from firmware import require, sha

HIF_OFFSET = 0x6C7B0F
DATA_OFFSET = 0x109DE
# Unicode code point -> (glyph ID, offset in original HIF data, byte count).
GLYPHS = {
    0x003A: (28, 0xA1B, 56),
    0x4F5C: (4578, 0x38673, 209),
    0x5B50: (4542, 0x379AA, 151),
    0x5E38: (1110, 0x762E, 254),
    0x8005: (4366, 0x349BF, 238),
    0x975E: (1522, 0xDA50, 155),
}
HIF_HASH = "da5a94c771e03a71cb6cc2dcfb7309ad5162f315f3206b790b6e002216833802"


class Outline(BasePen):
    """Use the same three samples per quadratic segment as the release."""

    def __init__(self, glyphs):
        super().__init__(glyphs)
        self.contours = []

    def _moveTo(self, point):
        self.current = [point]

    def _lineTo(self, point):
        self.current.append(point)

    def _qCurveToOne(self, control, end):
        start = self._getCurrentPoint()
        for i in range(1, 4):
            t = i / 3
            self.current.append(
                tuple(
                    (1 - t) ** 2 * a + 2 * t * (1 - t) * b + t * t * c
                    for a, b, c in zip(start, control, end)
                )
            )

    def _closePath(self):
        if self.current[-1] == self.current[0]:
            self.current.pop()
        self.contours.append(self.current)

    _endPath = _closePath


def extra_glyph(path):
    if path is None and os.environ.get("WINDIR"):
        path = Path(os.environ["WINDIR"]) / "Fonts" / "msyh.ttc"
    require(
        path is not None and Path(path).is_file(), "Sound requires a local --font path/to/msyh.ttc"
    )
    try:
        with TTFont(path, fontNumber=0) as font:
            glyphs = font.getGlyphSet()
            pen = Outline(glyphs)
            glyphs[font.getBestCmap()[0x5154]].draw(pen)
            upem = font["head"].unitsPerEm
    except (TTLibError, KeyError, NotImplementedError, struct.error) as exc:
        raise ValueError("Expected Microsoft YaHei msyh.ttc, face 0") from exc
    points, ends = [], []
    for contour in pen.contours:
        points.extend((round(x * 2048 / upem), round(y * 2048 / upem)) for x, y in contour)
        ends.append(len(points) - 1)
    count = len(points)
    require(0 < count < 256, "Unexpected U+5154 outline")
    xs, ys = zip(*points)
    blob = bytearray(
        struct.pack(
            "<HH6hH",
            0x12,
            len(ends),
            max(xs) - min(xs),
            max(ys) - min(ys),
            min(xs),
            max(ys),
            min(xs) - 1024,
            1760 - max(ys),
            count,
        )
    )
    blob.extend(ends[:-1])
    blob.extend(((1 << count) - 1).to_bytes((count + 7) // 8, "little"))
    flags = bytes(min(64, count - i) - 1 for i in range(0, count, 64))
    blob.extend(struct.pack("<H", len(flags)) + flags)
    px = py = 0
    for x, y in points:
        blob.extend(struct.pack("<hh", x - px, y - py))
        px, py = x, y
    return blob


def build(stock, path):
    hif = memoryview(stock)[HIF_OFFSET:]
    data = hif[DATA_OFFSET:]
    glyphs = {gid: data[offset : offset + size] for gid, offset, size in GLYPHS.values()}
    glyphs[0] = data[:0xCF]
    glyphs[3586] = extra_glyph(path)
    glyphs[65535] = b""
    codes = {cp: record[0] for cp, record in GLYPHS.items()}
    codes[0x5154] = 3586
    cmap = struct.pack("<H6x", len(codes) + 1)
    cmap += b"".join(struct.pack("<HHH", cp, gid, 1) for cp, gid in sorted(codes.items()))
    index = bytearray(struct.pack("<H", len(glyphs)))
    payload = bytearray()
    for gid, block in sorted(glyphs.items()):
        index.extend(struct.pack("<HIHH", gid, len(payload), 1, 0))
        payload.extend(block)
    header = bytearray(hif[:64])
    header[6] &= ~4
    offset = 64 + len(cmap)
    struct.pack_into("<6I", header, 0x28, 64, offset, offset + len(index), 0, 0, 0)
    packed = bytes(header + cmap + index + payload)
    require(sha(packed) == HIF_HASH, "Font mismatch. Check the version of msyh.ttc.")
    return packed
