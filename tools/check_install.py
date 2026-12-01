"""Locate the programs needed for one book exercise without opening a device."""
import argparse
import os
from pathlib import Path
import platform
import shutil
import sys

def firmware_prefix():
    default = "riscv-none-elf-" if os.name == "nt" else "riscv64-unknown-elf-"
    return os.environ.get("CROSS_COMPILE") or default

def main():
    prefix = firmware_prefix()
    groups = {
        "sim": ("iverilog", "vvp"),
        "view": ("gtkwave",),
        "ice40": ("yosys", "nextpnr-ice40", "icepack"),
        "iceprog": ("iceprog",),
        "formal": ("yosys", "sby", "yosys-smtbmc", "z3"),
        "firmware": tuple(prefix + s for s in ("gcc", "objdump", "objcopy", "readelf", "addr2line")),
        "au": ("vivado",),
    }
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("profile", choices=groups)
    args = parser.parse_args()
    print(f"Host {platform.system()} {platform.machine()}")
    print(f"Python {platform.python_version()} at {sys.executable}")
    print(f"Project {Path(__file__).resolve().parents[1]}")
    missing = []
    for name in groups[args.profile]:
        location = shutil.which(name)
        print(f"{name}: {location or 'MISSING'}")
        if location is None:
            missing.append(name)
    if missing:
        print("Check this shell against the installation chapter.")
        return 1
    print(f"FOUND {args.profile}. Run the chapter's functional check next.")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
