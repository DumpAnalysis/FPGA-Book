"""Build the book's freestanding RV32I assembly or C firmware with GNU tools."""
import argparse
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from bin2hex import image
from check_install import firmware_prefix

def build(mode, prefix):
    out = ROOT / "build" / ("firmware-" + mode)
    out.mkdir(parents=True, exist_ok=True)
    asm = mode == "asm"
    sources = ["firmware/bringup.S"] if asm else ["firmware/start.S", "firmware/main.c"]
    elf = out / "image.elf"
    binary = out / "image.bin"
    hexfile = out / "firmware.hex"
    # Only publish the loadable image once the tools and assembly comparison pass.
    hexfile.unlink(missing_ok=True)
    flags = ["-march=rv32i", "-mabi=ilp32", "-g", f"-fdebug-prefix-map={ROOT}=.",
             "-Os", "-ffreestanding", "-fno-builtin", "-msmall-data-limit=0",
             "-mno-relax", "-nostdlib", "-nostartfiles", "-Wl,--no-relax",
             "-T", "firmware/link.ld"]
    subprocess.run([prefix + "gcc", *flags, *sources, "-o", elf], cwd=ROOT, check=True)
    with (out / "listing.txt").open("wb") as listing:
        subprocess.run([prefix + "objdump", "-d", "-M", "no-aliases,numeric", elf],
                       cwd=ROOT, stdout=listing, check=True)
    subprocess.run([prefix + "objcopy", "-O", "binary", elf, binary], cwd=ROOT, check=True)
    data = image(binary.read_bytes())
    if asm and data != (ROOT / "firmware/bringup.hex").read_text(encoding="ascii"):
        raise ValueError("assembled words differ from firmware/bringup.hex")
    hexfile.write_bytes(data.encode("ascii"))
    print(hexfile.relative_to(ROOT).as_posix())

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("mode", choices=("asm", "c"), nargs="?", default="asm")
    args = parser.parse_args()
    try:
        build(args.mode, firmware_prefix())
    except (OSError, subprocess.CalledProcessError, ValueError) as exc:
        parser.exit(1, str(exc) + "\n")

if __name__ == "__main__":
    main()
