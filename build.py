"""Build a matched Wonder Lantern kit from stock Nikon Z6 C 3.80 firmware."""

import argparse
import json
import os
import subprocess
import sys
import tempfile
from pathlib import Path

sys.dont_write_bytecode = True
SRC = Path(__file__).resolve().parent / "src"
sys.path.insert(0, str(SRC))
from firmware import (  # noqa: E402
    COMMON,
    EG,
    FEATURES,
    check_file,
    read_stock,
    require,
    selected,
    write_new,
)


def grid_module(stock, args):
    """Grid has a separate compiler version. Pass only verified EG bytes on stdin."""
    if args.grid_wsl:
        command = ["wsl.exe", "-d", args.grid_wsl, "--exec", args.grid_python or "python3"]
    else:
        command = [args.grid_python or sys.executable]
    command.extend(["-B", "-m", "grid"])
    if args.gcc13_bin:
        command.append(str(args.gcc13_bin.resolve()))
    result = subprocess.run(command, input=stock, stdout=subprocess.PIPE, cwd=SRC, check=True)
    size = 16416
    require(len(result.stdout) == 2 * size, "Incomplete Grid compiler output")
    return result.stdout[:size] if args.language == "cn" else result.stdout[size:]


def compile_files(stock, names, args, work):
    """Compile only the requested files. Keep toolchain selection local to this process."""
    language = args.language
    files = {}
    if FEATURES["grid"] in names:
        files[FEATURES["grid"]] = grid_module(stock, args)

    if EG in names or FEATURES["battery"] in names:
        if args.gcc15_bin:
            os.environ["PATH"] = str(args.gcc15_bin.resolve()) + os.pathsep + os.environ["PATH"]
        version = subprocess.check_output(
            ["arm-none-eabi-gcc", "-dumpfullversion"], text=True
        ).strip()
        require(version == "15.2.1", f"Loader and battery require GCC 15.2.1, found {version}")
    if EG in names:
        import loader

        files[EG] = loader.build(stock, work)[language]
    if FEATURES["battery"] in names:
        import battery

        files[FEATURES["battery"]] = bytes(battery.compile_module(work)[0])
    if FEATURES["sound"] in names:
        import sound

        files[FEATURES["sound"]] = sound.build(stock, language, args.font)
    if FEATURES["slow"] in names:
        import slow

        files[FEATURES["slow"]] = slow.build(stock, language)
    if FEATURES["wifi"] in names:
        import wifi

        files[FEATURES["wifi"]] = wifi.REQUEST

    require(set(files) == set(names), "Build inventory mismatch")
    expected = json.loads((SRC / "expected.json").read_text(encoding="utf-8"))
    for name, data in files.items():
        check_file(f"{language}/{name}", data, expected)
    return {("loader/" if name == EG else "card/") + name: files[name] for name in names}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", type=Path, required=True, help="Original Z_6_0380.bin")
    parser.add_argument(
        "--output", type=Path, required=True, help="New output folder on your computer"
    )
    parser.add_argument("--language", choices=("cn", "en"), required=True)
    parser.add_argument("--mode", choices=("both", "loader", "card"), default="both")
    parser.add_argument(
        "--features", nargs="+", choices=FEATURES, help="Default: sound slow grid battery"
    )
    parser.add_argument(
        "--font", type=Path, help="Local msyh.ttc for the sound module (Windows auto-detect)"
    )
    tools = parser.add_argument_group("Arm toolchains")
    tools.add_argument("--gcc15-bin", type=Path, help="GCC 15.2.1 bin directory (default PATH)")
    grid = tools.add_mutually_exclusive_group()
    grid.add_argument("--gcc13-bin", type=Path, help="GCC 13.2.1 bin directory (default PATH)")
    grid.add_argument(
        "--grid-wsl", metavar="DISTRO", help="Run Grid compilation in this WSL distribution"
    )
    tools.add_argument("--grid-python", help="Python executable in the Grid environment")
    args = parser.parse_args()

    try:
        require(__debug__, "Compile without -O or PYTHONOPTIMIZE to enable layout checks")
        require(not args.output.exists(), "Choose a new output directory")
        features = args.features or ([] if args.mode == "loader" else COMMON)
        names = selected(args.language, args.mode, features)
        stock = read_stock(args.source)
        with tempfile.TemporaryDirectory(prefix="wl-z6-") as directory:
            files = compile_files(stock, names, args, Path(directory))
        print(write_new(args.output, files), end="")
    except (OSError, ValueError, ImportError, subprocess.CalledProcessError, RuntimeError) as exc:
        parser.exit(2, f"Z6: {exc}\n")


if __name__ == "__main__":
    main()
