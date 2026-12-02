# Electronic design automation

**Need** The iCE40 tools and companion  
**Produce** Four constraint reports  
**Check** Find the failure stage or physical ambiguity in each case.


Two LEDs make a useful specification. On the iCEstick, D2 should stay on and D1 should alternate between half a second on and half a second off. Suppose the simulator accepts the design, the FPGA tools produce a programming file, and the two LEDs have exchanged jobs. Which tool had enough information to catch the mistake?

**Electronic design automation (EDA)** is the use of computational tools to design, verify and implement electronic systems. The word *design* can refer to the logic we want, the physical device that will implement it, or the board that connects it to the outside world. Before reading a tool’s success message, identify which of those objects the tool examined. ([source 40](#source-40))

| What is being designed? | What the tools work on | A typical result |
| --- | --- | --- |
| Printed circuit board (PCB) | Components, pads and copper connections | A board layout and manufacturing files |
| Application-specific integrated circuit (ASIC) | Logic, library cells and the rules of a fabrication process | A chip layout prepared for fabrication |
| Field-programmable gate array (FPGA) | Logic, existing programmable cells, wires and pins | A configuration image for a particular target |

Your board already has its copper tracks. Its FPGA already contains the transistors, memory and programmable connections. Our FPGA tools decide how to use those resources. The physical track between package pin 99 and D1 is recorded in the iCEstick schematic. We must tell the implementation tool which logical signal belongs on pin 99. ([source 4](#source-4), [source 9](#source-9))

In the title of this book, CAD means computer-aided design. OSS CAD Suite packages several open-source EDA programs together. You write files and run tasks in VS Code. The Python driver chooses tools and passes arguments to them. The synthesis and routing programs do the work of constructing the FPGA implementation. ([source 1](#source-1), [source 9](#source-9), [source 15](#source-15))

Read this chapter before installation to understand the jobs the tools perform. To work at the keyboard, complete Chapter 3 and return to “Run the heartbeat experiment”. You can reproduce all four constraint cases without connecting hardware.

## Follow one design through two investigations

In a software project a test executable and a release binary can be built from some of the same source. An FPGA project also branches, but its products serve different purposes. A simulator runs a model on the laptop. An FPGA implementation describes which resources on a particular chip will form the circuit. Both branches use a register-transfer level (RTL) description. It specifies the values stored in registers and how logic computes their next values. A testbench is a second module that supplies the inputs and checks the resulting behavior. ([source 9](#source-9), [source 15](#source-15), [source 26](#source-26))

![Simulation and implementation ask different questions about shared RTL](evidence/eda/eda-flow.png)

Figure 2.1  The shared RTL describes circuit behavior. The testbench supplies stimulus and expected results. The board constraints give physical meaning to top-level ports and clocks. An output file from one branch answers a question about that branch.

The test in sim/tick_tb.v generates a clock, applies reset and checks a pulse generator with periods of one and three clock edges. Icarus compiles the design and testbench with iverilog. Its runtime, vvp, executes scheduled events. A failing comparison can name the first wrong edge. The VCD, a Value Change Dump, preserves signal transitions so we can inspect that edge in GTKWave. ([source 23](#source-23), [source 26](#source-26))

The board build selects boards/icestick.v as its top-level module. It instantiates the same pulse generator with a long period, connects it to a toggling register, and exposes LED ports. A file of pin and clock constraints completes the description of the target. USB enters the experiment when you choose to load the finished image. Building, simulating and reading the reports all work with the board unplugged.

## Read the circuit that survives synthesis

**Elaboration** resolves module instances, parameters, port widths and conditional hardware for the selected top. Think of choosing a concrete instantiation of a template. In rtl/demo.v, MODE selects the heartbeat, serial transmitter, processor or capture design. For the heartbeat, MODE is zero and FREQ is 12,000,000 on iCEstick. The metronome parameter FREQ/2 therefore becomes 6,000,000. Its output toggles a one-bit register twice each second. ([source 15](#source-15))

The two low output bits are especially revealing. The following assignment is taken from the heartbeat branch. Verilog concatenates the fields with the leftmost field in the most significant position.

```
assign leds = {6'd0, 1'b1, phase};
```

Bit 0 receives the changing register named phase. Bit 1 is tied high. The other six bits are zero. The iCEstick wrapper carries five LED bits to ports on the device. If a student tries to repair a dark D2 by changing the counter, this line suggests a cheaper test. Inspect the constant’s output assignment and the board mapping first.

**Synthesis** converts the elaborated logic into a network of connected cells. **Technology mapping** chooses cell types available for the selected family. A lookup table stores the truth table of a Boolean function. A flip-flop stores one bit at a clock edge. A dedicated carry path helps implement arithmetic such as incrementing a counter. A netlist records cells and connections. Placement will determine their locations. ([source 15](#source-15), [source 40](#source-40))

Open build/icestick-blink/net.json in VS Code and find the led port in the top module. In the recorded build its bits, listed least significant first, were [3, "1", "0", "0", "0"]. Here 3 is an internal net identifier. The string "1" means constant high. Neither is a package-pin number. The report helper decodes those fields and counts 35 SB_LUT4 cells and 21 SB_CARRY cells in this build. Identifiers and counts can change with the synthesis version.

A lint check can flag a width mismatch or an incomplete assignment early. Synthesis can also discard an entire signal whose value reaches no observable output. If a name visible in the RTL waveform disappears from the mapped design, follow its output and check the synthesis log before assuming that the tool lost the underlying function.

## Account for the time taken by the wires

The nextpnr tool packs compatible functions into physical logic cells, places them at legal sites, and routes nets along available connections. The 35 lookup tables and 21 carry cells in the mapped heartbeat fit, with its registers, into 42 packed logic cells. Adding the primitive counts would misstate the space occupied. The placement also gives each connection a particular route and therefore a modeled delay. ([source 9](#source-9), [source 15](#source-15))

A clock constraint tells the tools how much time a path has. **Static timing analysis** uses a timing model and constraints to examine paths without applying test vectors. For a setup check, slack is the required arrival time minus the modeled arrival time. Negative setup slack means the data can arrive late. A hold check examines data arriving too early and uses the opposite subtraction. Clock relationships and constraints determine which paths these claims cover. ([source 41](#source-41))

![Delay contributions in the routed iCEstick heartbeat](evidence/eda/eda-delay.png)

Figure 2.2  The selected register-to-register path took an estimated 6.079 ns. The chart groups the reported delay increments by kind. The clock-to-output and setup contributions are included in the total.

At 12 MHz the time between like clock edges is about 83.33 ns. The reported limiting period for this design corresponds to about 164.50 MHz. The path in the report starts and ends inside the counter. The fact that a light is our visible output does not make its wire the limiting path. The board oscillator continues to run at 12 MHz. Changing the analysis target to 500 MHz asks for 2 ns between edges. In our experiment the same mapped circuit could not meet that requirement. The route report records the failure even though the RTL test still passes.

## Run the heartbeat experiment

In VS Code open the companion folder containing lab.py. Activate OSS CAD Suite in the terminal as described in Chapter 3. The commands below simulate the tick, build the stock iCEstick heartbeat, then route one mapped netlist four times. The helper creates a fresh run directory under build/eda-study and prints its name. Each case has its own pins.pcf and route.log.

**Native x64 Windows, Command Prompt**

```
py -3 lab.py sim tick
py -3 lab.py build icestick blink
py -3 tools/eda_walk.py
```

**Ubuntu in WSL2, on an x64 or ARM64 Windows host**

```
python3 lab.py sim tick
python3 lab.py build icestick blink
python3 tools/eda_walk.py
```

Read the build/icestick-blink directory in the order below. The baseline ends with a 32,220-byte design.bin in the reference build. The baseline console should include “PASS tick periods 1 and 3”. At the end of the four cases, look for “PASS EDA experiments”. Two rejections are expected evidence in that second check. The four experimental cases stop after place and route. They leave the stock constraints and image in their original locations.

| Open this artifact | Question to ask |
| --- | --- |
| build/sim-tick/run.log and wave.vcd | At which simulated edge did the expected pulse occur? |
| synth.ys and synth.log | Which sources, top module and target-family mapping did Yosys use? |
| net.json | Is the marker tied high? Which bit still comes from a net? |
| route.log and route.json | Which package and clock did the router use? Which paths and resources does it report? |
| design.asc and design.bin | Which routed text configuration did IceStorm pack into the binary image? |

For the last four rows, look inside build/icestick-blink. Netlist JSON and route-report JSON play different roles despite sharing a file extension. If your tool release yields another timing estimate, compare the reported clock, the stage that produced the figure and the router seed before comparing the decimal places. ([source 9](#source-9))

## Diagnose three changes to the constraints

The helper passes the same net.json to every run. All four use iCE40HX1K, package TQ144 and seed 1. Compare each case with reference and look for the first stage at which a difference becomes observable.

| Case | Controlled change | Result in the reference run |
| --- | --- | --- |
| reference | Stock pins and 12 MHz | Route passes. D1 is assigned the heartbeat. |
| impossible-pin | Assign led[0] to package pin 999 | PCF loading fails. There is no such package pin. |
| tight-clock | Request 500 MHz in the clock constraints | The final timing check fails the 2 ns target. |
| swapped-leds | Exchange pins 98 and 99, keeping 12 MHz | Route and timing pass. The pin assignment predicts exchanged LED roles. |

**Exercise 2.1.** Open the impossible-pin log. Which message identifies the first error? Trace it to a file you can correct. Could changing rtl/tick.v make pin 999 a valid package pin?

**Exercise 2.2.** Compare the final frequency lines from reference and tight-clock. Record the target and achieved frequency for each. What, if anything, did editing the constraint change on the physical board?

**Exercise 2.3.** Compare pins.pcf in reference and swapped-leds. Follow the constant led[1] and the toggling led[0] to their package pins and LEDs. Which LED should stay on in each case? What would confirm the prediction on a board? ([source 4](#source-4))

The stock and swapped assignments both used 42 logic cells and reported 164.50 MHz in the recorded run. Those matching figures describe resource use and timing. They say nothing about which lamp the user saw. The two LED assignments in the PCF distinguish the configurations. The companion records the runs in evidence/eda/experiment.txt. The four outcomes agreed on native x64 Linux and on the Linux ARM64 tools under QEMU emulation.

## Inspect a width, a net and a mapped circuit

Run these three experiments from the activated companion directory. Each writes its inputs or results under build/inspect-rtl. On native Windows substitute py -3 for python3.

```
python3 tools/inspect_rtl.py lint
python3 tools/inspect_rtl.py implicit
python3 tools/inspect_rtl.py draw
```

Verilator reported zero warnings for logic4. For DIV=8 it flagged the two timer reloads in both UART versions as WIDTHTRUNC. The healthy expression narrows 7 to 111. The altered expression narrows 9 to 001. Both assignments deserve inspection. The fault test in Chapter 9 establishes which one violates the serial timing contract.

The implicit-net experiment connects a producer to sampl and a consumer to sample. With Icarus -Wall the loose file compiles and warns about both spellings. The strict file starts with the directive `default_nettype none and fails elaboration. The repair declares one wire named sample and connects both instances to it. Open loose.log, strict.log and fixed.log to see each boundary.

Open rtl.svg and mapped.svg in a browser. Select the output carry in each diagram. The first graph shows operations from the case statement. In the second, inspect the logic cells and carry connections that implement the same output. Yosys produces the DOT graphs. Graphviz renders the SVG files.

## Transfer the flow to Cu V2 and Au V2

The desktop CPU runs the EDA software. The FPGA family and package determine the cells, routing resources and programming format. The same x64 laptop can produce different configurations for Cu V2 and Au V2. An ARM64 WSL2 laptop can also build the Cu configuration using the Linux ARM64 tools. Keep these two meanings of *target* separate when selecting downloads or interpreting errors.

| Board | Physical implementation in this book | First clock to identify |
| --- | --- | --- |
| Lattice iCEstick | Yosys, nextpnr-ice40 and icepack for HX1K/TQ144 | 12 MHz oscillator, used directly |
| Alchitry Cu V2 | Yosys, nextpnr-ice40 and icepack for HX8K/CB132 | 100 MHz oscillator, then 25 MHz from the PLL |
| Alchitry Au V2 | Yosys for an open 7-series synthesis study. Native x64 Vivado builds the board image for the selected Artix-7 part. | 100 MHz oscillator, then 25 MHz from the MMCM |

On either WSL2 host run the commands below. Use py -3 in native x64 Windows. Inspect the clock named in the Cu route report. For Au, open build/au-synth-blink/synth.log and find MMCME2_BASE, the clock-manager primitive. This spelling is evidence that the design was mapped for the 7-series family. ([source 5](#source-5), [source 6](#source-6), [source 24](#source-24))

```
python3 lab.py build cu blink
python3 lab.py synth-au blink
```

When you need the Au board image, use the native x64 Vivado environment and the matching au35 or au50 build target from Chapter 19. The companion’s boards/au.tcl reads Verilog and XDC, synthesizes, places and routes, checks timing, and writes the bitstream. It starts from sources. The open Yosys netlist is a parallel way to inspect this design. The 35T example command is shown below. Use au50 for a board marked XC7A50T. Inspect clocks.rpt, timing.rpt and drc.rpt in the matching build directory. Chapters 11 and 24 show how to read the implementation reports. ([source 10](#source-10), [source 11](#source-11), [source 41](#source-41))

```
py -3 lab.py build au35 blink
```

## Choose evidence for the question

A useful debugging question names both the object and the observation. “Did it build?” leaves both implicit. “Does the selected port have a constant driver in the mapped netlist?” tells us exactly which file to open and what would disprove the proposed explanation.

| Question | Evidence that answers it |
| --- | --- |
| Did the pulse repeat after three edges in this test? | Read the Icarus test result, then inspect the tick waveform. |
| Can the pulse violate the stated property under the reset assumption? | Use the formal property and its assumptions. A failed check supplies a counterexample. Check the proof mode and bound when interpreting success. |
| Did the implementation meet its declared clock requirement? | Read the final routed timing report and check which paths and clocks were constrained. |
| Was the intended configuration loaded? | Compare the image hash at build and load, keep the programmer result, and observe the distinguishing board outputs after configuration. |

**Worked diagnosis.** A colleague sends a passing tick test, a passing 12 MHz route report and a photograph with D1 steadily lit. Request a short observation covering several seconds and D2 as well as D1. A still photograph cannot distinguish a constant high from the high half of a slow pulse. If D2 blinks while D1 stays lit, compare the actual PCF with the schematic and identify the loaded BIN. If D2 stays on and D1 never changes, follow the clock, reset and phase signal. The same single photograph supports both lines of inquiry.

Area, timing and power are different design questions. Packing gives us an area measure, and static analysis estimates timing. A change that improves timing may duplicate logic and alter switching activity. A claim about power needs its own estimate with activity assumptions, or a physical measurement under a stated workload. ([source 40](#source-40))

Later, a RISC-V processor adds another software build. Its assembler or compiler produces instruction bytes. Synthesis and implementation construct the processor and its peripherals. The firmware may initialize on-chip memory inside the FPGA image. A retirement trace can expose a wrong instruction while the FPGA implementation meets timing. The same habit applies to both flows. Preserve the input, the tool’s result and the observation that links them. ([source 16](#source-16), [source 17](#source-17), [source 18](#source-18))

## Hardware and tool references

<a id="source-1"></a>

**1.** [Suite and installation](https://github.com/YosysHQ/oss-cad-suite-build) · [Dated releases](https://github.com/YosysHQ/oss-cad-suite-build/releases) · [27 November assets and digests](https://api.github.com/repos/YosysHQ/oss-cad-suite-build/releases/tags/2026-11-27)

<a id="source-4"></a>

**4.** [Kit and original design downloads](https://www.latticesemi.com/Products/DevelopmentBoardsAndKits/iCEstick) · [EB82 user guide](https://www.latticesemi.com/view_document?document_id=50701)

<a id="source-5"></a>

**5.** [Cu V2 board](https://shop.alchitry.com/products/alchitry-cu-v2) · [Cu V2 schematic](https://cdn.alchitry.com/docs/Cu-V2/CuSchematic.pdf)

<a id="source-6"></a>

**6.** [Au V2 board and capacity selection](https://shop.alchitry.com/products/alchitry-au) · [Au V2 schematic](https://cdn.alchitry.com/docs/Au-V2/AuSchematic.pdf)

<a id="source-9"></a>

**9.** [nextpnr iCE40 documentation](https://github.com/YosysHQ/nextpnr/blob/main/docs/ice40.md) · [Project IceStorm](https://prjicestorm.readthedocs.io/en/latest/)

<a id="source-10"></a>

**10.** [UG903](https://docs.amd.com/r/en-US/ug903-vivado-using-constraints)

<a id="source-11"></a>

**11.** [write_bitstream](https://docs.amd.com/r/en-US/ug835-vivado-tcl-commands/write_bitstream)

<a id="source-15"></a>

**15.** [Synthesis tutorial](https://yosyshq.readthedocs.io/projects/yosys/en/latest/getting_started/example_synth.html) · [Memory handling](https://yosyshq.readthedocs.io/projects/yosys/en/latest/using_yosys/synthesis/memory.html)

<a id="source-16"></a>

**16.** [Getting started](https://yosyshq.readthedocs.io/projects/sby/en/latest/quickstart.html) · [Configuration reference](https://yosyshq.readthedocs.io/projects/sby/en/latest/reference.html)

<a id="source-17"></a>

**17.** [RV32I base integer instruction set](https://docs.riscv.org/reference/isa/unpriv/rv32)

<a id="source-18"></a>

**18.** [Repository at the bundled revision](https://github.com/YosysHQ/picorv32/tree/ef203c2b0a3fb793280f5114941416c425c5b461)

<a id="source-23"></a>

**23.** [GTKWave manual](https://gtkwave.github.io/gtkwave/)

<a id="source-24"></a>

**24.** [iCE40 Technology Library](https://www.latticesemi.com/-/media/LatticeSemi/Documents/TechnicalBriefs/FPGA-TN-02026-3-3-iCE40-Technology-Library.ashx?document_id=52206) · [icepll calculations](https://github.com/YosysHQ/icestorm/blob/main/icepll/icepll.cc) · [MMCME2_BASE](https://docs.amd.com/r/en-US/ug953-vivado-7series-libraries/MMCME2_BASE)

<a id="source-26"></a>

**26.** [Getting started](https://steveicarus.github.io/iverilog/usage/getting_started.html)

<a id="source-40"></a>

**40.** [IEEE design automation](https://technav.ieee.org/area/design-automation/) · [Siemens EDA overview](https://www.siemens.com/en-us/technology/electronic-design-automation-eda/) · [Synopsys glossary](https://www.synopsys.com/glossary/what-is-electronic-design-automation.html)

<a id="source-41"></a>

**41.** [UG904 implementation](https://docs.amd.com/r/en-US/ug904-vivado-implementation/Similarities-and-Differences-Between-Project-Mode-and-Non-Project-Mode) · [UG906 timing path details](https://docs.amd.com/r/en-US/ug906-vivado-design-analysis/Timing-Path-Details)

## Answers to the Chapter 2 exercises

**2.1** Pin 999 does not exist on this package. The later PCF-load error follows from that first diagnostic. Inspect the case’s `pins.pcf` and compare it with `boards/icestick.pcf` and the board documentation. A change to the counter cannot create a package pin.

**2.2** The reference requests 12 MHz and the tight case 500 MHz. In the recorded run each estimates 164.50 MHz. The tool passes the first target and fails the second. The stock oscillator continues to supply 12 MHz.

**2.3** The stock assignments put constant `led[1]` on pin 98 (D2) and toggling `led[0]` on pin 99 (D1). Exchanging the pins predicts steady D1 and blinking D2. Both routes meet timing. Observe the marked LEDs on a programmed board to check the prediction.
