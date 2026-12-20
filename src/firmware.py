"""Z6 (2018), C 3.80. The user's package is the only firmware input."""

import binascii
import hashlib
import struct
from pathlib import Path

ROOT = Path(__file__).resolve().parent
SOURCE_SIZE = 34923366
SOURCE_HASH = "ff978ffdf77c58c0b861a06e16d432d5886969f3cdd05d62f6c8e82e8a4cea54"
STOCK_HASH = "1e6348d58750e67372d0a8e363932c57ee9c04d0eb8f62803bcd19812df0d25c"
EG = "EG162080.BIN"
FEATURES = {
    "sound": "Shuttersound.bin",
    "slow": "Slowshutter.bin",
    "grid": "Grid.BIN",
    "battery": "BATDISP.BIN",
    "wifi": "WiFi5G.BIN",
}
COMMON = tuple(FEATURES)[:4]


def sha(data):
    return hashlib.sha256(data).hexdigest()


def require(condition, msg):
    if not condition:
        raise ValueError(msg)


def read_stock(path):
    import json

    samples = json.loads((ROOT / "stock_offsets.json").read_text(encoding="utf-8"))
    path = Path(path)
    msg = "请选择原厂 Z_6_0380.bin / Expected an unmodified Nikon Z6 C 3.80 package"
    require(path.is_file() and path.stat().st_size == SOURCE_SIZE, msg)
    source = path.read_bytes()
    require(len(source) == SOURCE_SIZE and sha(source) == SOURCE_HASH, msg + " (SHA-256)")
    # The second 64 KiB page decodes to zero. One known-zero position per
    # page class suffices to derive the relative mask over each 16 MiB cycle.
    body = memoryview(source)[32:]
    reference = body[65536:131072]
    shifts = [body[i] ^ reference[i % 65536] for i in samples]
    require(len(shifts) == 256, "Incomplete Z6 mask samples")
    pattern = int.from_bytes(reference, "little")
    ones = int.from_bytes(b"\x01" * 65536, "little")
    decoded = bytearray()
    for pos in range(0, len(body), 65536):
        page = body[pos : pos + 65536]
        mask = pattern ^ (shifts[(pos >> 16) & 255] * ones)
        decoded.extend(
            (int.from_bytes(page, "little") ^ mask).to_bytes(65536, "little")[: len(page)]
        )
    require(struct.unpack_from(">4I", decoded, 32) == (4, 176, 0, 0), "Invalid module directory")
    name, start, size = struct.unpack_from(">16sII", decoded, 112)
    require((name, start, size) == (b"eg1620_038000.bi", 581812, 33502842), "Unexpected EG entry")
    stock = bytes(decoded[start : start + size])
    require(
        sha(stock) == STOCK_HASH and not binascii.crc_hqx(stock, 0), "Stock EG checksum mismatch"
    )
    return stock


def check_file(name, data, expected):
    require(name in expected and sha(data) == expected[name], "SHA-256 mismatch: " + name)
    if name.endswith("/" + EG):
        require(len(data) == 33502842 and not binascii.crc_hqx(data, 0), "Invalid EG CRC")
    elif name.lower().endswith(".bin") and not name.endswith("/WiFi5G.BIN"):
        header = struct.unpack_from("<8I", data)
        require(
            header[:3] == (0x4352365A, 2, 0x03800600)
            and header[4] == len(data) - 32
            and header[5] == binascii.crc_hqx(data[:20] + bytes(4) + data[24:], 0),
            "Invalid module header or CRC: " + name,
        )


def selected(language, mode, features):
    require(
        language in ("cn", "en") and mode in ("both", "loader", "card"), "Invalid build options"
    )
    require(all(key in FEATURES for key in features), "Unknown feature")
    require(language == "cn" or "wifi" not in features, "5 GHz requires the Chinese loader")
    if mode == "loader":
        require(not features, "Loader-only mode does not accept features")
    if mode == "card":
        require(features, "请至少选择一个功能 / Select a feature")
    result = [EG] if mode != "card" else []
    return result + [file for key, file in FEATURES.items() if key in features]


def write_new(directory, files):
    """Commit a new output tree after verifying the files on disk."""
    import tempfile

    directory = Path(directory).absolute()
    require(
        not directory.exists() and not directory.is_symlink(),
        "输出目录已存在，请换一个新目录 / Choose a new output folder",
    )
    directory.parent.mkdir(parents=True, exist_ok=True)
    checksums = "".join(f"{sha(files[n])}  {n}\n" for n in sorted(files))
    with tempfile.TemporaryDirectory(prefix=".wl-z6-", dir=directory.parent) as temp:
        stage = Path(temp) / "finished"
        for name, data in {**files, "SHA256.txt": checksums.encode()}.items():
            target = stage / name
            require(
                not Path(name).is_absolute() and ".." not in Path(name).parts, "Invalid output path"
            )
            target.parent.mkdir(parents=True, exist_ok=True)
            with target.open("xb") as stream:
                stream.write(data)
            if sha(target.read_bytes()) != sha(data):
                raise OSError("Read-back mismatch: " + name)
        require(not directory.exists(), "Output already exists")
        stage.rename(directory)
    return checksums
