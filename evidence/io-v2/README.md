# Alchitry Io V2 laboratory record

The per-board exercises and a blank bench sheet appear in [IO_V2.md](../../IO_V2.md). These data were collected on 29 November 2026.

## Simulation

Native Linux x86-64 ran Icarus Verilog 13.0. The full regression passed all twelve named RTL tests, including the separate 47-retirement processor check. On the panel test, both the healthy and altered firmware produced UART bytes `4f 4b 0a`. The decoded panel read `000f` for the healthy program. The fault test observed `0005` and identified the expected assertion. The same panel test and mutation were repeated with ARM64 Linux Icarus 14.0 (development build) from the 2026-11-27 OSS CAD Suite under QEMU user-mode emulation on x86-64 Linux.

| File | What it records |
| --- | --- |
| [healthy.log](healthy.log) / [fault.log](fault.log) | Native simulator outcomes. The final DETECTED line is the build driver's classification of the expected failure. |
| [wave.vcd](wave.vcd) | Actual native baseline signal transitions through the debouncer, display and UART. |
| [scan.csv](scan.csv) / [scan.png](scan.png) | The 32-clock 1248 frame captured from the output pins of the simulation and the plot made from it. |
| [center.png](center.png) | Two time windows of the captured Center-button signals. |
| [panel.png](panel.png) | An original functional locator based on Alchitry’s component-side layout. |
| [cu-route.json](cu-route.json) | The native nextpnr report matching prebuilt/cu-io.bin. |

## Cu V2 implementation

Both runs used the HX8K/CB132, seed 1, two 4-Kbit RAMs and one PLL. Each file was 135100 bytes. The table records the estimated maximum frequency for the 25 MHz clock.

| Execution environment | Estimated MHz | Logic cells | Assigned I/O |
| --- | --- | --- | --- |
| Native Linux x64 | 67.723 | 3910/7680 | 76/95 |
| Linux ARM64 under QEMU | 69.166 | 3910/7680 | 76/95 |

Native x64 used Yosys 0.71 and nextpnr-ice40 0.11.1. ARM64 used Yosys 0.71+134 and nextpnr-ice40 0.11.1-132. See [the ARM64 environment](../arm64-checks.txt) for full versions.

- Native Linux x64 SHA-256 `dcf2a643fbb9e4ce96d58975790c3c02a98e7600a343d0f95290790b0709f2d6`.
- Linux ARM64 under QEMU SHA-256 `0899e8204592df59f2c90957b723c8f0cba4bd8cfeedb165edb0060b3913eaf5`.
 
The packaged [cu-io.bin](../../prebuilt/cu-io.bin) is the native x64 build. Builds made by different tool revisions may have different routing and hashes. Copies of one built file must preserve its hash.

## Exercise variations

The deliberate LED bit-7 inversion stopped the healthy panel test at the walking-one check. With the board scan slot set to 6250000, the testbench's own eight-clock override kept the accelerated panel test passing. This slower-display Cu build routed at an estimated 70.791 MHz for the 25 MHz target. A separate Cu build with the staged erroneous firmware produced a different BIN. Rebuilding with the default firmware reproduced the baseline BIN byte for byte. The processor-only trace comparison reported the first divergent instruction at retirement order 4, PC 0x00000010, with expected 0x00730333 and observed 0x00130313.

## Au V2 checks

Yosys 0.71 mapped the shared design with its Au wrapper to 7-series cells. The resulting top has 31 input and 45 output bits. Both the base and Io XDC were evaluated as Tcl to compare all 76 assignments with the netlist ports. Every port has a unique package pin and LVCMOS33. The 65 expansion-pin assignments were also compared with the vendor connector map and both official FTG256 package tables. Used expansion signals are in banks 14 and 35. See [hardware sources](../../IO_V2.md#hardware-sources) and [the 65-row mapping](../../boards/io_v2_pins.csv).

These checks did not run Vivado implementation, Windows, WSL integration or a physical stack. Timing numbers above are router estimates. Complete the bench sheet on each actual board.
