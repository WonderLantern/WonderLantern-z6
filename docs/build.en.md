# Build Wonder Lantern Z6

[Home](../README.en.md) · [简体中文](build.md)

## Stock input

| Item | Value |
| --- | --- |
| Camera | Original Nikon Z6 C 3.80 |
| File | `Z_6_0380.bin` |
| Size | 34,923,366 bytes |
| SHA-256 | `ff978ffdf77c58c0b861a06e16d432d5886969f3cdd05d62f6c8e82e8a4cea54` |

Place the file one level above the repository and run commands from the repository root. Choose a new output directory for each build.

## Build environment

Use Python 3.12 or 3.14 with assertions enabled. Run `python -m pip install -r src/requirements.txt` to install Keystone and FontTools.

| Target | Tools or local files |
| --- | --- |
| Long exposure and Wi-Fi card files | Python and Keystone |
| Shutter sound in both editions | FontTools and a local copy of Microsoft YaHei `msyh.ttc` |
| Loader and battery | Arm GNU Toolchain 15.2.Rel1, GCC `15.2.1` |
| Grid | Arm GCC `13.2.1`, binutils, C headers and libgcc |

The [sound font builder](../src/sound/font.py) reads the original glyph table from the stock firmware and the outline of U+5154 from the first face of Microsoft YaHei. It assembles the font in memory. Windows searches the system fonts directory automatically. On other platforms, specify the local file with `--font /path/to/msyh.ttc`.

## Full build

### Windows with WSL

Put GCC 15.2.1 on the Windows PATH. Use Ubuntu 24.04 with `gcc-arm-none-eabi` 13.2.1 and `python3-venv` in WSL. Create the Grid build environment in PowerShell.

```powershell
wsl -d Ubuntu-24.04 --exec python3 -m venv .venv
wsl -d Ubuntu-24.04 --exec .venv/bin/python -m pip install keystone-engine==0.9.2
$gridPython = (wsl -d Ubuntu-24.04 --exec realpath -s .venv/bin/python).Trim()
```

These commands build all five Chinese features and all four English features.

```powershell
python build.py --source ../Z_6_0380.bin --language cn --features sound slow grid battery wifi --output output/cn --grid-wsl Ubuntu-24.04 --grid-python "$gridPython"
python build.py --source ../Z_6_0380.bin --language en --output output/en --grid-wsl Ubuntu-24.04 --grid-python "$gridPython"
```

### Both compilers on the same system

Use `--gcc15-bin` and `--gcc13-bin` to select the two toolchain `bin` directories. Replace the sample paths with local paths.

```sh
python build.py --source ../Z_6_0380.bin --language cn --output output/cn-default --gcc15-bin /opt/arm-15/bin --gcc13-bin /opt/arm-13/bin --font /path/to/msyh.ttc
```

## Selected files

```sh
python build.py --source ../Z_6_0380.bin --language cn --mode loader --output output/loader-cn
python build.py --source ../Z_6_0380.bin --language en --mode card --features sound slow --output output/en-pair
```

| Option | Meaning |
| --- | --- |
| `--language cn` / `en` | Select the Chinese or English edition |
| `--mode both` / `loader` / `card` | Build both by default, the loader alone or card modules alone |
| `--features` | Defaults to `sound slow grid battery`. An explicit list selects only the named modules. Omit this option for a loader-only build |
| `wifi` | Additional Chinese option that requests the `US / -1` wireless profile |

## Output and source

`loader/` contains `EG162080.BIN` and `card/` contains the feature modules. The build checks the [full release hashes](../src/expected.json), writes the files and verifies them on disk. Each output directory has its own `SHA256.txt`. The [repository manifest](../SHA256.txt) covers source, documentation, kits and audio samples.

- [Loader layout](../src/loader/layout.json) lists each source file, section name, address, length, assembly method and leading byte count to skip, in write order. [Patch sites](../src/loader/sites.json) describe instruction and data edits.
- [Sound](../src/sound/) and [long exposure](../src/slow/) each have a `menus.json` file and share [text styles](../src/text_style.s).
- [Grid menus and rendering](../src/grid/menu/) and [crop metadata](../src/grid/crop/) compile separately. [Battery](../src/battery/) handles startup and rendering. [Wi-Fi](../src/wifi.py) builds the Chinese loader extension and its opt-in file.
