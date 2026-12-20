"""Isolated GCC 13 build. Receive a verified EG in memory and return both modules."""

import os
import subprocess
import sys
import tempfile
from pathlib import Path

from firmware import STOCK_HASH, require, sha


def check_toolchain(version):
    output = subprocess.check_output(["arm-none-eabi-gcc", "-dumpfullversion"], text=True).strip()
    require(output == version, f"Expected Arm GCC {version}, found {output}")


def run():
    if not __debug__:
        raise RuntimeError("Run without -O so compile-time layout assertions are enabled")
    if len(sys.argv) == 2:
        os.environ["PATH"] = str(Path(sys.argv[1]).resolve()) + os.pathsep + os.environ["PATH"]
    check_toolchain("13.2.1")
    stock = sys.stdin.buffer.read()
    require(sha(stock) == STOCK_HASH, "Grid stock identity mismatch")
    from . import build

    with tempfile.TemporaryDirectory() as work:
        result = build(stock, Path(work))
    sys.stdout.buffer.write(result["cn"] + result["en"])


if __name__ == "__main__":
    run()
