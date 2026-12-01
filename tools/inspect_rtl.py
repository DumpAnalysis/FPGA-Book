"""Small Chapter 2 experiments. Run from an activated OSS CAD Suite terminal."""
import argparse
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "build" / "inspect-rtl"


def run(arguments, log, expect_success=True):
    result = subprocess.run(arguments, cwd=OUT, text=True, errors="replace",
                            stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    (OUT / log).write_text(result.stdout, encoding="utf-8")
    print(f"{log}: exit {result.returncode}")
    if (result.returncode == 0) != expect_success:
        raise SystemExit(result.stdout or f"Unexpected exit code for {arguments[0]}")
    return result.stdout


def lint():
    logic = ROOT / "rtl" / "logic4.v"
    uart = ROOT / "rtl" / "uart_tx.v"
    altered = OUT / "uart_altered.v"
    source = uart.read_text(encoding="utf-8")
    assert source.count("timer <= DIV - 1") == 2
    altered.write_text(source.replace("timer <= DIV - 1", "timer <= DIV + 1"), encoding="utf-8")
    for tag, top, path, options in [
        ("logic", "logic4", logic, []),
        ("healthy", "uart_tx", uart, ["-GDIV=8"]),
        ("altered", "uart_tx", altered, ["-GDIV=8"])
    ]:
        result = run(["verilator", "--lint-only", "-Wno-fatal", "--top-module", top,
                      *options, str(path)], "lint-" + tag + ".log")
        warnings = [s for s in result.splitlines() if s.startswith("%Warning")]
        for warning in warnings:
            print(warning)
        print(f"{top} ({tag}): {len(warnings)} warning headings")


def draw():
    source = ROOT / "rtl" / "logic4.v"
    for tag, passes in [("rtl", "proc; opt"), ("mapped", "synth_ice40 -top logic4")]:
        script = OUT / (tag + ".ys")
        script.write_text(f'read_verilog "{source.as_posix()}"\n{passes}\n'
                          f'show -format dot -prefix {tag} logic4\n', encoding="utf-8")
        run(["yosys", "-s", script.name], f"draw-{tag}.log")
        run(["dot", "-Tsvg", tag + ".dot", "-o", tag + ".svg"], "dot-" + tag + ".log")
        print(OUT / (tag + ".svg"))


def implicit():
    body = ("module leaf(input i, output o); assign o=i; endmodule\n"
            "module top(input a, output y);\n"
            "  leaf u0(a, sampl);\n"
            "  leaf u1(sample, y);\n"
            "endmodule\n")
    for tag, prefix in [("loose", ""), ("strict", "`default_nettype none\n")]:
        path = OUT / (tag + ".v")
        path.write_text(prefix + body, encoding="utf-8")
        log = run(["iverilog", "-g2012", "-Wall", "-s", "top", "-o", tag + ".vvp",
                   path.name], tag + ".log", expect_success=(tag == "loose"))
        print(log.strip())
    fixed = OUT / "fixed.v"
    fixed.write_text("`default_nettype none\n" + body.replace("  leaf u0(a, sampl);",
                     "  wire sample;\n  leaf u0(a, sample);"), encoding="utf-8")
    run(["iverilog", "-g2012", "-Wall", "-s", "top", "-o", "fixed.vvp", fixed.name], "fixed.log")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("experiment", choices=("lint", "draw", "implicit"))
    selected = parser.parse_args().experiment
    OUT.mkdir(parents=True, exist_ok=True)
    {"lint": lint, "draw": draw, "implicit": implicit}[selected]()
