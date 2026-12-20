# Wonder Lantern Z6

[简体中文](README.md) · **English** · [Developer guide](CONTRIBUTING.en.md) · [Full build guide](docs/build.en.md) · [License](LICENSE)

Loader and feature sources for the original Nikon Z6 C 3.80, matching the Chinese and English editions of December 14, 2026. Build locally with Nikon’s original `Z_6_0380.bin`.

## Installation and updates

[Chinese kit](cn/) · [English kit](en/) · [Sample sounds](SHUTTER/) · [Audio requirements](SOUND_SPEC.en.md)

1. Power off and back up the card. Keep `SHUTTER/`, `ShuttersoundMEM.SEL`, `SlowshutterMEM.sel` and `GridMEM.SEL`.
2. Use files from a single edition. For a first install or edition change, copy `EG162080.BIN` and the selected modules to the card root. Keep only one update file there. Remove `WiFi5G.BIN` before switching to English.
3. With a charged battery, open Setup → Firmware version and follow the prompts. Keep the camera powered and the card in place during the update. Restart and wait for card access to finish.
4. With the matching loader installed, power off, change only the card modules and restart. All four shared modules together add three Setup entries for sound, long exposure and guides, plus the battery percentage in rear live view.

## Features and source

| Feature | Build option | Output |
| --- | --- | --- |
| [Shared loader and menus](src/loader/) | `--mode loader` | `EG162080.BIN` |
| [Shutter sound](src/sound/) · 15 slots and seven volume levels | `sound` | `Shuttersound.bin` |
| [Long exposure](src/slow/) · Up to 900 seconds with a top LCD countdown | `slow` | `Slowshutter.bin` |
| [Framing guides](src/grid/) · Guides, masks and NEF crop metadata | `grid` | `Grid.BIN` |
| [Rear battery percentage](src/battery/) | `battery` | `BATDISP.BIN` |
| [5 GHz Wi-Fi](src/wifi.py) · Optional in the Chinese edition | `wifi` | `WiFi5G.BIN` |

## Build the long exposure module

Place the original firmware one level above the repository. Run these commands from the repository root.

```sh
python -m pip install -r src/requirements.txt
python build.py --source ../Z_6_0380.bin --language en --mode card --features slow --output output/slow-en
```

The build writes `output/slow-en/card/Slowshutter.bin` and `output/slow-en/SHA256.txt`. For the Chinese edition, use `--language cn` and a new output directory.

## Matched editions

| Language | Loader SHA-256 prefix | Features |
| --- | --- | --- |
| Chinese `cn` | `e05ef59c` | Sound, long exposure, guides, battery and optional 5 GHz Wi-Fi |
| English `en` | `1e4e572e` | Sound, long exposure, guides and battery |

[Build the full kit](docs/build.en.md) · [Full release hashes](src/expected.json) · [File checksums](SHA256.txt)
