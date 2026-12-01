"""Attribute retirement counts and first orders to ELF source locations."""
import argparse
import csv
import os
from pathlib import Path
import subprocess


def annotated_sites(trace, elf, executable):
    sites = {}
    with trace.open(newline="", encoding="ascii") as stream:
        for record in csv.DictReader(stream):
            pc = int(record["pc"], 16)
            if pc not in sites:
                sites[pc] = [int(record["order"]), 0]
            sites[pc][1] += 1
    if not sites:
        raise ValueError("empty retirement trace")
    addresses = [f"0x{pc:x}" for pc in sites]
    result = subprocess.run([executable, "-f", "-e", str(elf), *addresses],
                            check=True, capture_output=True, text=True)
    lines = result.stdout.splitlines()
    if len(lines) != len(sites) * 2:
        raise ValueError("unexpected addr2line output")
    for i, (pc, (first, count)) in enumerate(sites.items()):
        yield pc, first, count, lines[2*i], lines[2*i+1]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("trace", type=Path)
    parser.add_argument("elf", type=Path)
    default = os.environ.get("CROSS_COMPILE", "riscv64-unknown-elf-") + "addr2line"
    parser.add_argument("--addr2line", default=default)
    args = parser.parse_args()
    print("PC        first  count  function / source")
    for pc, first, count, fn, loc in annotated_sites(args.trace, args.elf, args.addr2line):
        print(f"{pc:08x}  {first:5}  {count:5}  {fn}  {loc}")


if __name__ == "__main__":
    main()
