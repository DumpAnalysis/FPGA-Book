"""Replay the book's iCEstick constraint experiments on one mapped netlist."""
import hashlib
import json
import re
import shutil
import subprocess
import sys
import tempfile
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def constraint_variants(original):
    """Keep the stock constraints everywhere except the statement under test."""
    replacements = {
        "impossible-pin": {"set_io led[0] 99": "set_io led[0] 999"},
        "tight-clock": {"set_frequency clk 12": "set_frequency clk 500"},
        "swapped-leds": {
            "set_io led[0] 99": "set_io led[0] 98",
            "set_io led[1] 98": "set_io led[1] 99",
        },
    }
    lines = original.splitlines()
    variants = {"reference": original}
    for name, edits in replacements.items():
        if any(lines.count(statement) != 1 for statement in edits):
            raise ValueError("This exercise uses the original boards/icestick.pcf from the companion.")
        variants[name] = "\n".join(edits.get(line, line) for line in lines) + "\n"
    return variants


def summarize_netlist(path):
    top = json.loads(path.read_text(encoding="utf-8"))["modules"]["top"]
    bits = top["ports"]["led"]["bits"]
    cells = Counter(cell["type"] for cell in top["cells"].values())
    print("Mapped netlist  SHA-256 " + hashlib.sha256(path.read_bytes()).hexdigest())
    print(f"LED outputs     led[1] = {bits[1]}, led[0] = net {bits[0]}")
    print(f"Mapped cells    {cells['SB_LUT4']} SB_LUT4, {cells['SB_CARRY']} SB_CARRY")


def run_variant(executable, netlist, destination, name, constraints):
    folder = destination / name
    folder.mkdir()
    (folder / "pins.pcf").write_text(constraints, encoding="ascii")
    frequency = "500" if name == "tight-clock" else "12"
    args = [executable, "--hx1k", "--package", "tq144", "--json", str(netlist),
            "--pcf", "pins.pcf", "--freq", frequency, "--seed", "1",
            "--asc", "design.asc", "--report", "route.json"]
    run = subprocess.run(args, cwd=folder, stdout=subprocess.PIPE,
                         stderr=subprocess.STDOUT, text=True, errors="replace")
    log = run.stdout
    (folder / "route.log").write_text(log, encoding="utf-8")
    if name == "impossible-pin":
        if run.returncode and any("999" in line and "pin" in line.lower() for line in log.splitlines()):
            return "REJECTED  package pin 999"
    elif name == "tight-clock":
        if run.returncode and re.search(r"FAIL at\s+500(?:\.0+)?\s*MHz", log, re.I):
            return "REJECTED  500 MHz timing constraint"
    elif run.returncode == 0:
        route = json.loads((folder / "route.json").read_text(encoding="utf-8"))
        clocks = list(route["fmax"].values())
        if len(clocks) == 1:
            clock = clocks[0]
            if abs(clock["constraint"] - 12) < 0.01 and clock["achieved"] >= clock["constraint"]:
                cells = route["utilization"]["ICESTORM_LC"]["used"]
                return f"PASS      {cells} packed cells, estimated {clock['achieved']:.2f} MHz"
    raise RuntimeError(f"Unexpected result for {name}, exit {run.returncode}. Read {folder / 'route.log'}")


def main():
    netlist = ROOT / "build/icestick-blink/net.json"
    if not netlist.is_file():
        raise FileNotFoundError("Build the baseline first with lab.py build icestick blink.")
    executable = shutil.which("nextpnr-ice40")
    if not executable:
        raise RuntimeError("Activate OSS CAD Suite in this terminal so it can find nextpnr-ice40.")
    variants = constraint_variants((ROOT / "boards/icestick.pcf").read_text(encoding="ascii"))
    parent = ROOT / "build/eda-study"
    parent.mkdir(parents=True, exist_ok=True)
    destination = Path(tempfile.mkdtemp(prefix="run-", dir=parent))
    print("Reports in " + str(destination))
    summarize_netlist(netlist)
    for name, constraints in variants.items():
        outcome = run_variant(executable, netlist, destination, name, constraints)
        print(f"{name:15} {outcome}")
    print("PASS EDA experiments")


if __name__ == "__main__":
    try:
        main()
    except (OSError, RuntimeError, ValueError, KeyError) as exc:
        sys.exit(str(exc))
