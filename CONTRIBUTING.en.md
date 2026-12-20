# Wonder Lantern Z6 developer guide

[简体中文](CONTRIBUTING.md) · **English** · [Home](README.en.md) · [Environment and build commands](docs/build.en.md)

This guide covers the Chinese and English editions for the original Z6 C 3.80. Start with [a one-character menu change](#change-one-menu-character) to load stock firmware, build a module and inspect the resulting bytes on a computer. No camera connection is required.

## Which files does a change affect?

| Task | Start here | What to check |
| --- | --- | --- |
| Change sound menus, preview or gain | [Menu assembly](src/sound/menu.s), [menu data](src/sound/menus.json), [resource codec](src/sound/codec.py) | Both editions of `Shuttersound.bin`, 15 slots, seven volume levels, restart behavior and playback on each burst frame |
| Change long exposure menus or countdown | [Menu](src/slow/menu.s), [countdown](src/slow/countdown.s), [module layout](src/slow/__init__.py) | Check the switch, top LCD countdown and saved settings in `Slowshutter.bin`. Changes to `SLOTS` also affect the [loader exposure tables](src/loader/tables.py) |
| Change guide patterns or order | [Drawing](src/grid/menu/guides.inc), [menu](src/grid/menu/native_menu.c), [resources](src/grid/resources.py) | Check `Grid.BIN` on LCD and EVF and restore all ten saved slots. See [crop](src/grid/crop/) for metadata |
| Change battery rendering | [Drawing](src/battery/render.c), [module entry](src/battery/module.c), [startup](src/battery/boot.c) | Check `BATDISP.BIN` at 0, 9, 10, 99 and 100 and with invalid readings. Startup changes also affect the loader |
| Change the Wi-Fi option | [Chinese loader extension and opt-in file](src/wifi.py) | Chinese `EG162080.BIN` and the eight-byte `WiFi5G.BIN`. English retains stock wireless behavior |
| Change startup or shared menus | [Loader build](src/loader/__init__.py), [shared menu](src/loader/menu.s), [section layout](src/loader/layout.json) | Both `EG162080.BIN` images and all affected modules |

## Change one menu character

Replace `&` with `+` in the English title `Long Exposure & Countdown`. Both characters use the same number of UTF-16LE bytes, so all subsequent strings stay in place.

1. Run `python -m pip install -r src/requirements.txt` at the repository root. Place the original firmware at `../Z_6_0380.bin`.
2. Find entry `0x49c` under `en` in [slow/menus.json](src/slow/menus.json). The key is an offset into the menu buffer. Its value starts with `2600`. Strings encode literal bytes as hex. Arrays identify a stock EG offset and a byte count to copy.
3. Start `python -B` at the repository root and paste the code below. The temporary change affects only the in-memory menu data. The source files, release binaries and reference hashes stay intact.

```python
import binascii
import struct
import sys
from pathlib import Path
from unittest.mock import patch

sys.path.insert(0, "src")
import slow
from common import source
from firmware import read_stock, sha

stock = read_stock(Path("../Z_6_0380.bin"))
original = slow.build(stock, "en")
assert original == Path("en/Slowshutter.bin").read_bytes()

layout = source("slow/menus.json")
label = layout["en"]["0x49c"]
assert label.startswith("2600")
layout["en"]["0x49c"] = "2b00" + label[4:]
with patch.object(slow, "source", return_value=layout):
    candidate = slow.build(stock, "en")

assert len(candidate) == len(original) == 12320
changes = [i for i, (a, b) in enumerate(zip(original, candidate)) if a != b]
assert changes == [0x14, 0x15, 0x27F8]
assert "Long Exposure + Countdown".encode("utf-16le") in candidate
stored = struct.unpack_from("<I", candidate, 20)[0]
assert stored == binascii.crc_hqx(candidate[:20] + bytes(4) + candidate[24:], 0)
print([hex(i) for i in changes], sha(candidate))
```

The example prints the changed offsets and the candidate SHA-256 digest.

```text
['0x14', '0x15', '0x27f8'] bd59bb26bc57a6ff4c206cd9ce5f55e44c7bfc97ce0a973f35b49e0494ea77be
```

The two changed checksum bytes are at `0x14` and `0x15`. The edited character byte is at file offset `0x27f8`. The menu buffer uses a separate origin, which puts the character at `0x49c` within that buffer.

To change the title in your own branch, edit the same entry on disk. Run `slow.build(stock, "en")` to inspect the candidate in memory. The release path in [build.py](build.py) compares each result with [expected.json](src/expected.json). A changed result triggers `SHA-256 mismatch` before any output is published until the revised release hashes are reviewed and recorded.

## Trace the build from command line to loader

1. In [firmware.py](src/firmware.py), `read_stock()` checks the package and extracted EG. `selected()` selects files by edition, output mode and feature list.
2. In [build.py](build.py), `compile_files()` calls the feature builders. A [separate process](src/grid/__main__.py) compiles Grid with GCC 13.2.1. The loader and battery use GCC 15.2.1.
3. In [common.py](src/common.py), `sections()` splits assembly at `.section .text.name` boundaries. Each section has its own label scope. Each row of [layout.json](src/loader/layout.json) gives the path, section, virtual address, expected length, assembly method and optional leading byte count to skip. Subtract `0x10020000` from a virtual address to obtain its EG file offset.
4. The loader writes the sections, resource tables, bridges and [fixed patches](src/loader/sites.json) in order. Entries marked `thumb` are assembled at their target addresses. The others contain literal bytes. Inspect the final write ranges, including the startup audio at offsets `[0xEA00, 0xEF7C)` and the style table used by the paired-device menu.
5. `check_file()` verifies identity and checksums. `write_new()` reads files back before publishing the new output directory. The [build guide](docs/build.en.md) lists the commands.

### Card module interface

Sound, long exposure, Grid and battery share a 32-byte little-endian header. The offsets below are measured from the start of the file.

| Offset | Field |
| --- | --- |
| `0x00`, `0x04`, `0x08` | Magic `0x4352365A`, ABI `2`, target `0x03800600` |
| `0x0C` | Entry offset. Battery uses `0x40` and the other three use zero |
| `0x10` | Body length in bytes, excluding the header |
| `0x14` | Clear all four bytes of this field before computing `binascii.crc_hqx(data, 0)` over the entire packet |
| `0x18`, `0x1C` | Reserved, both zero |

Wi-Fi uses a separate eight-byte opt-in record. Grid also has a fixed `guide_submit` entry at `0x2C5C`. See the [Grid packet builder](src/grid/__init__.py).

## Add a feature

- **Extend an existing module.** Check available space, entry offsets and the saved settings format. When reordering guides, review label order in [resources.py](src/grid/resources.py) and slot conversion in [native_menu.c](src/grid/menu/native_menu.c). Restore existing pattern IDs to test compatibility.
- **Add a module.** Place the source under `src/`. Register its option and filename in `FEATURES` in [firmware.py](src/firmware.py) and connect its builder to `compile_files()`. `COMMON` uses the first four entries. Append a new option to keep the existing defaults.
- **Load the new file on the camera.** Define file identification, memory ownership, startup timing and fallback behavior for missing or damaged input. Extend the shared loader if a new entry is required. Registering a command-line option only controls which files are generated.
- **Add menu text.** Sound and long exposure share [text_style.s](src/text_style.s). Check lengths, alignment and relocations when resizing strings. [font.py](src/sound/font.py) builds the sound font from stock and local font inputs. Grid uses [locale_block()](src/grid/compile.py) to populate a separate 384-byte region.

## Verify and submit

1. **Host.** Reproduce the unchanged target first. Record the input hash, compiler versions, command and output hashes. Compare sizes, changed ranges, entries and CRC values. Check both editions and saved preferences.
2. **Startup and menus.** After shared loader changes, test all 32 combinations of sound, long exposure, Grid, battery and CardIO from initialization. With saved settings, all four user modules and no CardIO, verify that three Setup entries appear together and the rear display shows battery percentage. CardIO is a separate compatibility module. Test the Chinese Wi-Fi option independently.
3. **Emulator and camera.** Record each environment and its results separately. Cover startup with no modules, missing or damaged files, restart, Paired devices and Firmware version. Check LCD and EVF separately for display changes.
4. **Submission.** Describe the goal, affected files and whether users need a loader update. For a reviewed release, update [expected.json](src/expected.json), both language editions of the documentation and [SHA256.txt](SHA256.txt). The repository manifest uses relative paths and excludes itself. Follow the [project license](LICENSE).
