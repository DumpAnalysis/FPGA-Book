# FPGA Development with OSS CAD Suite
Companion to *FPGA Development with OSS CAD Suite: From Digital Logic to RISC-V Using Lattice iCEstick and Alchitry Cu/Au/Io V2*.

The companion address is [github.com/DumpAnalysis/FPGA-Book](https://github.com/DumpAnalysis/FPGA-Book).

For a fresh laptop, start with [Obtaining and installing the tools](SETUP.md). The first check runs without a board. The book’s two opening primers introduce electronics and waveforms for readers with a programming background.

With Git installed, run the following command from the directory in which you want to keep the project. It creates a folder named `fpga-labs`.

```text
git clone https://github.com/DumpAnalysis/FPGA-Book.git fpga-labs
```

For a browser download, choose **Code → Download ZIP** on GitHub and extract `FPGA-Book-main`. Open that folder, or rename it `fpga-labs` to match the commands below. If you received the separate book-edition ZIP, extract it and open its `fpga-labs` folder. In every case, open the directory that directly contains `lab.py`, `rtl`, `sim` and `.vscode`.

| Working environment | VS Code on Windows | OSS CAD Suite archive |
| --- | --- | --- |
| Native Windows 11 x64 | Windows x64 | windows-x64 |
| Ubuntu in WSL2 on Windows 11 x64 | Windows x64 with the WSL extension | linux-x64 |
| Ubuntu in WSL2 on Windows 11 ARM64 | Windows Arm64 with the WSL extension | linux-arm64 |

Use Python 3.10 or later. The native x64 Windows launcher is `py -3`. Both Ubuntu routes use `python3`. In Ubuntu check `uname -m` and `dpkg --print-architecture`. ARM64 prints `aarch64` and `arm64`, and x64 prints `x86_64` and `amd64`. [SETUP.md](SETUP.md) links the three dated downloads and gives their SHA-256 checks. One board or no board is sufficient to begin.

## Electronic design automation

[Chapter 2 and the EDA lab](EDA.md) follow the heartbeat from RTL to a board configuration. After setup, build the stock iCEstick blink target, then run `python3 tools/eda_walk.py` (native x64 Windows: `py -3 tools/eda_walk.py`). The experiment routes one netlist under four constraint sets. It uses no USB connection.

## Windows Command Prompt
```bat
cd /d C:\fpga\fpga-labs
call C:\eda\oss-cad-suite\environment.bat
py -3 lab.py sim all
py -3 lab.py build icestick blink
```

## Ubuntu in x64 or ARM64 WSL2
```bash
cd ~/src/fpga-labs
source ~/tools/oss-cad-suite/environment
python3 lab.py sim all
python3 lab.py sim scope
python3 lab.py fault firmware
python3 lab.py build cu scope
```

For VS Code choose **Terminal → Run Task** in the native Windows window or in a WSL window launched with `code .` in Ubuntu. Set OSS_CAD_ROOT if the suite is installed outside the default locations above. The shell files used by these tasks activate the matching suite. Windows and WSL working copies have their own build directories.

## Projects
- `lab.py sim NAME` runs logic, tick, button, fifo, uart, capture, scope, fabric, soc, detector, elastic or io. `all` runs all twelve. VCDs, logs and the SoC retirement CSV appear in build/sim-NAME.
- `lab.py build BOARD DESIGN` builds blink, serial or scope on icestick, cu, au35 or au50. The processor design, soc, and the Io V2 design, io, target cu, au35 and au50. For Au implementation, transfer the matching sources, XDC and firmware to an x64 computer and use a native x64 Vivado command prompt with Artix-7 device support. Select au35 or au50 from the actual FPGA marking. The Au uses Vivado for implementation. All boards share the RTL simulation flow. Build results go to build/BOARD-DESIGN.
- `lab.py fault NAME` stages an isolated tick, uart, firmware, address or io-firmware mutation. A detected expected failure makes the negative test succeed. Logs and VCD go under build/fault-NAME. Try `python3 tools/checktrace.py build/fault-firmware/retire.csv` to locate the divergence; this individual comparison intentionally exits nonzero.
- `lab.py gates` compares 100 samples of an RTL tick with its mapped iCE40 netlist. `lab.py synth-au soc` maps the Au design to 7-series primitives with Yosys and retains its JSON and synthesis log.
- `lab.py formal` runs the PERIOD=3 SBY prove and cover tasks with Z3. Look under build/formal-tick.
- `python3 firmware/build.py asm` on Ubuntu or `py -3 firmware\build.py asm` on Windows builds with the host’s bare-metal GNU toolchain. Use `c` for the alternate C image. For native Windows install xPack as described in SETUP.md.
- `bash firmware/build.sh asm` rebuilds the baseline using a bare-metal GNU RV32-capable compiler and compares the result to the supplied image. `bash firmware/build.sh c` builds the alternate C image. Use `sim soc --image build/firmware-c/firmware.hex` or `build cu soc --image build/firmware-c/firmware.hex` after lab.py. The assembly-specific reference trace runs only for the default image.

## Alchitry Io V2 experiments

Follow [Four experiments with the Alchitry Io V2](IO_V2.md) once on Cu V2 and again on Au V2. Use one Io V2 per run. In VS Code choose **FPGA: simulate Io V2**, or run `python3 lab.py sim io` in either WSL2 architecture. On native x64 Windows use `py -3 lab.py sim io`. The scan waveform, the 65-pin connector map, board build commands, fault injection and blank bench sheet are included. Read the Au part marking to choose the matching Vivado target.

## Board observations
The heartbeat has a constant LED1 and a 1 Hz LED0. The serial design additionally sends ASCII U every half-second. The scope freezes an event buffer on sample 6 and replays the digits 3456. The SoC writes 0F to the low LEDs and sends bytes 4F 4B 0A once after reset. Serial settings are 115200 8N1 without flow control. Open the terminal before resetting the SoC.

For stock iCEstick, `iceprog build/icestick-blink/design.bin` writes the onboard SPI flash and replaces the stored design. For Cu V2 use Alchitry Loader on the x64 Windows laptop. A Cu BIN built in ARM64 WSL2 is portable to this loader. Compare the original and copied BIN with SHA-256, then use the flash action with that image. For Au V2 use its RAM action for a volatile load, or its flash action for persistence, with Vivado's generated BIN. See the book for USB ownership, pinouts, recovery observations and clock constraints. Builds do not automatically program hardware.

## Sources and evidence
The vendor directory contains PicoRV32 at commit ef203c2b0a3fb793280f5114941416c425c5b461 and its upstream license. The rest of the project uses the Python standard library and the external FPGA tools named in the book. See evidence/README.md for observed results and their test boundaries. The prebuilt directory contains seven Chapter 24 reference BIN files plus the Chapter 27 Cu Io V2 BIN, all built on Linux. See evidence/implementation.csv for the Chapter 24 builds and [the Io V2 results](evidence/io-v2/README.md) for the panel build. These images were not exercised on physical boards. No Au bitstream is included. Chapter 26 and tools/symbolize.py connect the supplied assembly and C traces to debug-enabled firmware images.

The [ARM64 check record](evidence/arm64-checks.txt) includes the FPGA and firmware tool versions, all eleven simulations, four detected faults, proof and cover, three routed image digests and the Au open synthesis result. The ARM64 executables ran under QEMU on Linux. Chapter 3 supplies the separate checks for a physical Windows-on-Arm WSL2 installation.


## Signal views and source inspection

Open any waveform with its matching saved list. For example, run `python3 lab.py sim tick` and then `gtkwave build/sim-tick/wave.vcd views/tick.gtkw`. Use Zoom Fit to see the run, then zoom into the edge you need. The twelve files under views use the exact signal paths from their testbenches. On Windows use `py -3` for the Python commands.

Run `python3 tools/inspect_rtl.py lint`, `python3 tools/inspect_rtl.py implicit` and `python3 tools/inspect_rtl.py draw` from an activated suite terminal. Read [EDA.md](EDA.md) for what the width warnings mean and how to inspect the two circuit graphs.

[The 27 November Linux x64 build record](evidence/suite-20261127-x64/README.md) contains the eight route reports, the comparison with distributed bitstream digests and the captured Chapter 16 waveform. The board-specific XDC now carries the seven configuration properties used by the Alchitry 2.0.63 builder for both Au V2 parts. Local Vivado reports and bench records are still required.

The [Cu blink cross-platform check](evidence/cu-blink-recheck.md) gives the measured x64 and emulated ARM64 results, both full image hashes, and the experiment that isolates the difference to the place-and-route run.

## License

The [PolyForm Strict License 1.0.0](LICENSE.md) applies to the original companion material. Dmitry Vostokov grants readers additional permission. For private, noncommercial use, you may edit the first-party files and create new works based on them as required by a lab task in this book. This covers exercises, experiments, extensions, and individual lab steps. Redistribution of the author’s material, including in modified copies or new works, requires separate permission. The bundled PicoRV32 core retains its [ISC License](vendor/COPYING).
