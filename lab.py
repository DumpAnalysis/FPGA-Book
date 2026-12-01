"""Build and inspect the book projects. Run from any directory with Python 3.10+."""
import argparse
from pathlib import Path
import shutil
import subprocess
import sys
from tools.checktrace import compare

ROOT = Path(__file__).resolve().parent
TESTS = {"logic":["rtl/logic4.v"],"tick":["rtl/tick.v"],"button":["rtl/button.v"],
         "detector":["rtl/detector.v"],"elastic":["rtl/elastic.v"],
         "fifo":["rtl/fifo4.v"],"capture":["rtl/capture4.v"],"uart":["rtl/uart_tx.v"],
         "scope":["rtl/tick.v","rtl/capture4.v","rtl/uart_tx.v","rtl/scope_beacon.v"],
         "fabric":["rtl/uart_tx.v","rtl/fabric.v"],
         "soc":["vendor/picorv32.v","rtl/uart_tx.v","rtl/fabric.v","rtl/soc.v"]}
TESTS["io"] = [*TESTS["soc"], "rtl/button.v", "rtl/io_display.v", "rtl/io_lab.v"]
DESIGNS = {"blink":0,"serial":1,"soc":2,"scope":3,"io":4}
BOARDS = ("icestick","cu","au35","au50")
FAULTS = {"tick":("tick","FAIL tick edge="),"uart":("uart","FAIL uart wanted="),
          "firmware":("soc","FAIL soc LED"),"address":("soc","FAIL soc trap="),
          "io-firmware":("io","FAIL io CPU display wanted=000f got=0005")}

def run(argv, folder, name):
    print("+",subprocess.list2cmdline(list(map(str,argv))), flush=True)
    proc = subprocess.run(list(map(str,argv)),cwd=folder,stdout=subprocess.PIPE,
                          stderr=subprocess.STDOUT,text=True,errors="replace")
    (folder/name).write_text(proc.stdout,encoding="utf-8")
    if proc.returncode:
        print(proc.stdout[-5000:])
        raise RuntimeError(f"exit {proc.returncode}; see {folder/name}")
    return proc.stdout

def folder_for(label, image=None):
    path=ROOT/"build"/label
    path.mkdir(parents=True,exist_ok=True)
    source = Path(image).resolve() if image else ROOT/"firmware/bringup.hex"
    words = source.read_text(encoding="ascii").split()
    if len(words)!=256 or any(len(w)!=8 or any(c not in "0123456789abcdefABCDEF" for c in w) for w in words):
        raise ValueError("image requires 256 lines of eight hexadecimal digits")
    (path/"firmware.hex").write_text("\n".join(words)+"\n", encoding="ascii")
    return path

def prepare_test(name, folder, fault=None):
    sources=[ROOT/f for f in TESTS[name]]
    if fault in ("tick","uart"):
        original=sources[0].read_text()
        a,b=("count == PERIOD - 1","count == PERIOD - 2") if fault=="tick" else ("timer <= DIV - 1","timer <= DIV + 1")
        altered=folder/sources[0].name
        altered.write_text(original.replace(a,b,1) if fault=="tick" else original.replace(a,b),encoding="utf-8")
        sources[0]=altered
    elif fault in ("firmware","address","io-firmware"):
        image=folder/"firmware.hex"; words=image.read_text().split()
        if fault in ("firmware","io-firmware"): words[4]="00130313"   # addi x6,x6,1
        else: words[0]="100012b7"                 # lui x5,0x10001
        image.write_text("\n".join(words)+"\n",encoding="ascii")
    return sources+[ROOT/"sim"/(name+"_tb.v")]

def simulate(name, image=None, fault=None):
    folder=folder_for("fault-"+fault if fault else "sim-"+name,image)
    for filename in ("wave.vcd","retire.csv","test.vvp","run.log"):
        (folder/filename).unlink(missing_ok=True)
    sources=prepare_test(name, folder, fault)
    args=["iverilog","-g2012","-s","tb","-o","test.vvp"]
    if name=="soc": args.append("-DRISCV_FORMAL")
    run(args+sources,folder,"compile.log")
    out=run(["vvp","test.vvp"],folder,"run.log")
    print(out.rstrip())
    if fault:
        if FAULTS[fault][1] not in out: raise RuntimeError("expected detector did not fire")
        print("DETECTED",fault)
    elif "FAIL " in out or "PASS "+name not in out: raise RuntimeError("test did not pass")
    elif name=="soc" and image is None:
        print("PASS trace",compare(folder/"retire.csv",ROOT/"firmware/bringup.hex"),"retirements")

def ypath(p):
    return '"'+p.as_posix().replace('"','\\"')+'"'

def design_sources(board, design):
    if design == "io":
        return [ROOT/f for f in [*TESTS["io"], "boards/release_reset.v", f"boards/{board}_io.v"]]
    sources=TESTS["soc"]+["rtl/tick.v","rtl/capture4.v","rtl/scope_beacon.v","rtl/demo.v"]
    if board!="icestick": sources.append("boards/release_reset.v")
    return [ROOT/f for f in sources+["boards/"+board+".v"]]

def synth_au(design,image):
    out=folder_for("au-synth-"+design,image)
    sources=" ".join(ypath(p) for p in design_sources("au", design))
    lines=["read_verilog "+sources]
    if design != "io":
        lines.append(f"chparam -set MODE {DESIGNS[design]} top")
    lines.extend(["synth_xilinx -family xc7 -top top","stat","write_json net.json"])
    (out/"synth.ys").write_text("\n".join(lines)+"\n",encoding="utf-8")
    run(["yosys","-s","synth.ys"],out,"synth.log")
    print(out/"synth.log")

def compare_gates():
    out=folder_for("gates-tick")
    script="read_verilog "+ypath(ROOT/"rtl/tick.v")+"\n"
    script+="chparam -set PERIOD 3 tick\nsynth_ice40 -top tick\nrename tick gate_tick\nwrite_verilog -noattr gate_tick.v\n"
    (out/"map.ys").write_text(script,encoding="utf-8")
    run(["yosys","-s","map.ys"],out,"synth.log")
    exe=shutil.which("yosys")
    data=Path(exe).resolve().parent.parent/"share"/"yosys"
    if not (data/"ice40/cells_sim.v").is_file():
        data=Path(run(["yosys-config","--datdir"],out,"datdir.log").strip())
    model=data/"ice40/cells_sim.v"
    run(["iverilog","-g2012","-DNO_ICE40_DEFAULT_ASSIGNMENTS","-s","tb","-o","test.vvp",
         ROOT/"rtl/tick.v",out/"gate_tick.v",model,ROOT/"sim/gates_tb.v"],out,"compile.log")
    result=run(["vvp","test.vvp"],out,"run.log")
    print(result.rstrip())
    if "PASS gates" not in result or "FAIL " in result: raise RuntimeError("mapped comparison failed")

def build(board, design, image):
    if board == "icestick" and design == "io":
        raise ValueError("The Alchitry Io V2 uses the Cu V2 or Au V2 expansion connectors.")
    if board=="icestick" and design=="soc":
        raise ValueError("The book targets the SoC to Cu V2 and Au V2; use sim soc on iCEstick track.")
    out=folder_for(board+"-"+design,image)
    mode=DESIGNS[design]
    for filename in ("design.bin","design.bit"):
        (out/filename).unlink(missing_ok=True)
    if board.startswith("au"):
        part="xc7a"+board[2:]+"tftg256-2"
        if not shutil.which("vivado"): raise RuntimeError("run inside a Vivado command environment")
        cmd=[shutil.which("vivado"),"-mode","batch","-source",ROOT/"boards/au.tcl","-tclargs",ROOT,part,str(mode)]
        run(cmd,out,"vivado-build.log")
    else:
        script="read_verilog "+" ".join(ypath(p) for p in design_sources(board, design))+"\n"
        if design != "io":
            script+=f"chparam -set MODE {mode} top\n"
        script+="synth_ice40 -top top -json net.json\nstat\n"
        (out/"synth.ys").write_text(script,encoding="utf-8")
        run(["yosys","-s","synth.ys"],out,"synth.log")
        dev,pkg,freq=("hx1k","tq144","12") if board=="icestick" else ("hx8k","cb132","25")
        pins = "cu_io.pcf" if design == "io" else board+".pcf"
        run(["nextpnr-ice40","--"+dev,"--package",pkg,"--json","net.json","--pcf",
             ROOT/"boards"/pins,"--asc","design.asc","--freq",freq,"--seed","1",
             "--report","route.json"],out,"route.log")
        run(["icepack","design.asc","design.bin"],out,"pack.log")
    print(out/"design.bin")

def main():
    p=argparse.ArgumentParser(description=__doc__)
    cmd=p.add_subparsers(dest="command",required=True)
    sim=cmd.add_parser("sim"); sim.add_argument("name",choices=[*TESTS,"all"]); sim.add_argument("--image")
    f=cmd.add_parser("fault"); f.add_argument("name",choices=FAULTS)
    b=cmd.add_parser("build"); b.add_argument("board",choices=BOARDS); b.add_argument("design",choices=DESIGNS)
    b.add_argument("--image")
    au=cmd.add_parser("synth-au"); au.add_argument("design",choices=DESIGNS); au.add_argument("--image")
    cmd.add_parser("gates")
    cmd.add_parser("formal")
    a=p.parse_args()
    if a.command=="sim":
        for name in TESTS if a.name=="all" else [a.name]: simulate(name,a.image)
    elif a.command=="fault": simulate(FAULTS[a.name][0],fault=a.name)
    elif a.command=="synth-au": synth_au(a.design,a.image)
    elif a.command=="gates": compare_gates()
    elif a.command=="formal":
        dst=ROOT/"build"/"formal-tick"; dst.mkdir(parents=True,exist_ok=True)
        for task in ("prove","cover"):
            run(["sby","-f","-d","../build/formal-tick/"+task,"tick.sby",task],ROOT/"formal",dst/("run-"+task+".log"))
            print((dst/task/"status").read_text().strip())
    else: build(a.board,a.design,a.image)

if __name__=="__main__":
    try: main()
    except (OSError,RuntimeError,ValueError) as exc:
        print(exc,file=sys.stderr); sys.exit(1)
