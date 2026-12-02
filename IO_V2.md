# Four experiments with the Alchitry Io V2

**Need** Icarus, or an Io V2 stacked on Cu V2 or Au V2  
**Produce** Panel traces or a completed observation sheet  
**Check** Read the CPU result on the display and distinguish a frozen value from live inputs.


A serial terminal prints OK. Has the processor calculated the right answer? In the fourth experiment we will run two programs that print the same three bytes and give different answers on the panel. The first three experiments build confidence in the instrument we will use to tell them apart.

The Io V2 is a stackable expansion board. Its switches and pushbuttons give the FPGA inputs. Its 24 small LEDs and four display digits make FPGA outputs visible. The program runs in the FPGA on the Cu V2 or Au V2 underneath. One Io V2 can serve both bases in turn. These experiments need a USB data cable and the V2 boards, with no breadboard, jumper wires or soldering. [Hardware sources](#hardware-sources)

Disconnect USB and any other power before fitting or removing the Io. Match the mating connectors and outlines, check alignment at both ends, and press evenly near the connectors. Reconnect USB to the base. With the Io logo upright, find the three banks of eight switches and LEDs, the display at upper left and the buttons at upper right. The rightmost bank is bank 0. Keep the base board’s reset button distinct from the five buttons on the Io. [Hardware sources](#hardware-sources)

![Io V2 front-panel landmarks](evidence/io-v2/panel.png)

Component-side view with the logo upright. Each lower bank has eight LEDs above eight switches. The numbers inside the display locate its four digit positions. [Hardware sources](#hardware-sources)

| Io control | What the four digits show |
| --- | --- |
| Up, or reset on the base | Live value of the low 16 switch bits |
| Center | Count of accepted Center presses, in hexadecimal |
| Down | Lamp test, all four digits show 8 with their points lit |
| Left | Snapshot of the low 16 switch bits at that press |
| Right | Last value the processor wrote to its LED register |


## Build and load the same experiment on two bases

The 24 small Io LEDs always follow the switches, whichever view is selected. Press one button at a time. Base LED 5 is a fixed marker for this design. LEDs 0 through 4 on the base indicate held buttons in the table’s order. Base LED 6 reports a bus fault and LED 7 a processor trap.

Open the companion folder containing lab.py in VS Code. In Terminal, Run Task, choose “FPGA: simulate Io V2”. From a shell already set up using Chapter 3, the equivalent command is one of the following. Each invocation compiles the RTL and writes the simulated waveform and scan table under build/sim-io.

```
py -3 lab.py sim io
```

```
python3 lab.py sim io
```

Use the first command in native x64 Windows and the second in x64 or ARM64 Ubuntu in WSL2. Check for “48 LED patterns passed”, the three UART bytes and “CPU=000f”. Keep the resulting run.log with the waveform. The simulator can check the design before you attach the expansion board.

| Physical base | Build from the fpga-labs folder |
| --- | --- |
| Cu V2 | In either WSL2 architecture run python3 lab.py build cu io. In the native Windows suite prompt run py -3 lab.py build cu io. |
| Au V2 | On any suite host, lab.py synth-au io maps to 7-series primitives. For a loadable image use py -3 lab.py build au35 io or py -3 lab.py build au50 io in a native x64 Windows Vivado environment with Artix-7 support. |

The Cu build reads boards/cu_io.pcf. The Au build combines boards/au.xdc for the base with boards/au_io.xdc for the expansion. Read the Au device marking. Select au35 for XC7A35T and au50 for XC7A50T. From ARM64 WSL2, transfer the entire source project with its firmware and constraints to the x64 Vivado host. Open synthesis produces a netlist. The subsequent Vivado run implements the selected part and produces its BIN. See Chapters 3 and 19 for installation, clock reports and the loader.

On the x64 Windows laptop, use Alchitry Loader with the matching build/cu-io/design.bin, build/au35-io/design.bin or build/au50-io/design.bin. Use Flash for Cu. For a first Au trial, load to RAM, which loses its contents on a power cycle. A flash write replaces the stored image. A copied BIN must have the same SHA-256 at both ends. After loading, release base reset and look for base LED 5.

## Experiment 1. Trace a switch all the way to an LED

A switch in its active position presents a logic one. On this V2 board a pull-down resistor gives an open switch a defined zero. Two flip-flops in series sample each switch into the FPGA clock domain. The parallel output drives the 24 discrete LEDs, where one lights an LED. The display uses different polarity, which we will examine in Experiment 3. [Hardware sources](#hardware-sources)

1. Reset the base and set all switches off. Expect all 24 small Io LEDs dark and the display at 0000. Turn on just one switch in the rightmost bank. Use the ON marking as a guide. Record which LED lights and the value on the display. Move the single one through all 24 positions, returning the previous switch to off each time.
2. Turn all 24 switches on. Walk a single zero through the same positions. A stuck-low LED can pass the all-off check. A stuck-high LED can pass the all-on check. Keep a separate record for each direction.
3. Set banks 2, 1 and 0 to A5, 3C and 81 respectively. In binary these are 10100101, 00111100 and 10000001. Expect the LEDs to read A53C81 and the digits to read 3C81. Move a switch in bank 2. Only the LEDs should change.

| RTL signal | Io connector | Cu FPGA pin | Au FPGA pin |
| --- | --- | --- | --- |
| io_dip[0] | A66 | H11 | B2 |
| io_led[0] | A70 | E12 | C6 |
| io_button[1] | A22 | E4 | H3 |
| io_select[0] | A4 | H3 | P9 |
| io_segment[0] | A9 | B1 | J1 |

The connector name identifies the same contact on both stacks. Each base routes that contact to its own FPGA package. Use boards/io_v2_pins.csv for all 65 expansion signals. For example, Alchitry’s bank 1, bit 0 is bit 8 of our flat Verilog vector. If a low-bank LED fails, compare the corresponding digit value. A correct digit narrows the search to the LED output path. [Hardware sources](#hardware-sources)

**Change one output bit.** In a working copy of rtl/io_lab.v, replace the io_led assignment with the line below. Predict the LED that will read backwards. Run sim io. The first mismatch in build/sim-io/run.log reads “FAIL io walking one wanted=000001 got=000081”. Open wave.vcd from the same directory and compare tb.dip and tb.leds at the end of the first four-clock settling interval. Their XOR, 000080, identifies bit 7. Restore the original assignment and rerun the test.

```
assign io_led = dip_sync ^ 24'h000080;
```

## Experiment 2. Separate a press, a held level and a snapshot

Software can count keyboard events while a key remains held. In this circuit we build the distinction ourselves. A button starts as a voltage. The synchronizer samples it, the debouncer accepts a stable change, and a one-clock pulse marks the accepted press. The held level lasts until a debounced release. The counter consumes the pulse. A base LED displays the level.

1. Press base reset and release it. Hold Center for one second. Base LED 1 should stay on, while the display settles at 0001 and stays there. Release Center, wait briefly, and press it again. Expect 0002. Keep that second press down for another second and check for a repeat.
2. Set the low switch banks to 12 and 34. Press Up and check 1234. Without touching the switches, press Left once. Now change them to AB and CD. The small LEDs follow the new value while the digits hold 1234. Press Up again. The digits should change to AbCd, the seven-segment rendering of ABCD.
3. Press each of the five buttons separately. Watch base LEDs 0, 1, 2, 3 and 4 for Up, Center, Down, Left and Right respectively. If a button lights the wrong base LED, trace its connector mapping. If the correct LED responds but the count repeats, inspect the event consumed by the counter.

The board default BUTTON_SAMPLES in rtl/io_lab.v is 250,000 samples. It passes that value to SAMPLES in rtl/button.v, whose standalone default is 4. At 25 MHz the board threshold is 10 ms. The accelerated testbench sets four samples so bounce and release fit in a short trace. In GTKWave expand tb.dut, add buttons from tb and held and pressed from dut, and display bit 1 for Center. Find a short raw pulse with no accepted press. Next find a held level spanning many clocks but only one press pulse.

![Center button, held level and accepted pulse in the recorded waveform](evidence/io-v2/center.png)

Two windows from the recorded Center-button trace. A two-clock pulse is discarded. When the later press persists, held rises at 32.82 µs and pressed stays high for one 40 ns clock.

A snapshot captures the switch word the clock sees on one edge. Each switch has its own synchronizer. Moving several mechanical switches creates intermediate words. Set the entire word, wait until the live indication settles, and then press Left. If the saved value looks unexpected, write down the last stable live word before changing the design.

## Experiment 3. Read the bus behind four steady digits

Press Up and set the low switch banks to 12 and 48. You see 1248, although the four digits share eight segment wires. The controller selects one digit at a time. A low digit-select bit enables that digit. A low segment bit lights that segment in the enabled digit. Segment bits 0 through 6 are a through g and bit 7 controls the decimal point. [Hardware sources](#hardware-sources)

| Digit position | Glyph | Select, hex | Segments, hex |
| --- | --- | --- | --- |
| Rightmost, 0 | 8 | E | 80 |
| 1 | 4 | D | 99 |
| 2 | 2 | B | A4 |
| Leftmost, 3 | 1 | 7 | F9 |

Open build/sim-io/wave.vcd in GTKWave and add tb.select_n and tb.segments in hexadecimal. Find the 1248 frame or inspect the 32 rows of build/sim-io/scan.csv. First decode a row with select E and segments 80. Seven zero bits light the seven strokes of 8. The high point bit leaves its dot dark. Identify a row with select F. All digits are off in that row, whatever the segment byte.

![Four active-low digit-select traces for the simulated 1248 frame](evidence/io-v2/scan.png)

The recorded frame scans from right to left. Each shaded interval spans two simulator clocks with all digits disabled. The labels above the traces give the visible digit and segment byte. Source data are in scan.csv.

## Distinguish a scan fault from a segment fault

The simulated frame uses eight clocks per digit. The board design sets 25,000 clocks per digit. At 25 MHz a clock lasts 40 ns, a digit slot lasts 1 ms and all four slots take 4 ms. Each digit is refreshed 250 times per second. Identify the horizontal strokes from top to bottom as a, g and d. On the left, f sits above e. On the right, b sits above c. The point has its own wire. The same two-clock interval between enabled digits lasts 80 ns on the board. It lets the shared segment bus change while every digit is off.

4. Press Down. Check each of the seven strokes and the point on all four digits. Expect 8.8.8.8. with four lit points. Press Up and check that all points go dark. On the trace, inspect the frame around this view change. rtl/io_display.v takes a snapshot of the word at the four-digit boundary so a frame uses one complete value.
5. In the 1248 capture, compare clocks 8, 9 and 10. The select values are F, F and D. The segment values are 80, 99 and 99. Write down when the old digit was disabled, when the new segment byte appeared and when the next digit was enabled. The same order should hold at each boundary.

| Observation | First comparison |
| --- | --- |
| One whole digit is dark during the lamp test | Check that its select code appears and that other digits show every stroke. Follow that digit’s select wire to the matching package pin. |
| The same stroke is missing on every 8 | Check the one shared segment bit during an enabled slot. Then inspect its package assignment. |
| 8421 appears in place of 1248 | Compare the decoded bytes with the physical digit positions. Reversed digit selection can preserve every individual glyph. |
| An extra faint stroke appears during a transition | Examine the order of disable, update and enable. If simulated ordering passes, record the physical symptom and brightness separately. |

**Slow the scan until you can watch it.** In rtl/io_lab.v, change the default SLOT_CYCLES from 25000 to 6250000, then build the io design for the base on your bench. At 25 MHz each digit now stays selected for nearly a quarter of a second. Set 1248 and predict the first two glyphs as the scan moves from right to left. The answer is 8, then 4. The simulation still uses its own eight-clock override. Restore 25000, rebuild and reload before the next experiment.

The VCD establishes digital ordering inside the model. A bench observation adds information about the real connector, LED brightness and driver switching. Keep the scan table and a photograph or written description together when the two observations differ.

## Experiment 4. Diagnose two programs that both print OK

The healthy program adds the numbers 1 through 5. It writes the sum to a memory-mapped LED register, then sends the constants 4F, 4B and 0A over UART. The display’s Right view reads the register. The serial message does not depend on the sum.

1. With the baseline image loaded, open the base board’s serial port before pressing and releasing base reset. Use 115200 baud, 8 data bits, no parity, one stop bit and no flow control. In native Windows, for example, run py -3 -m serial.tools.miniterm COM7 115200, substituting the actual COM port. Record the banner, then press Right and record all four digits.
2. Stage the controlled firmware error in simulation. The command changes one instruction in the copy under build/fault-io-firmware. It checks for the specific incorrect digits. The following commands use Ubuntu. Substitute py -3 for python3 in native Windows.

```
python3 lab.py sim io
python3 lab.py fault io-firmware
```

| Observation | Healthy image | Mutated image |
| --- | --- | --- |
| UART bytes | 4F 4B 0A | 4F 4B 0A |
| Digits after Right | 000F | 0005 |
| Base fault and trap LEDs | Both off | Both off |

3. Look for “FAIL io CPU display wanted=000f got=0005” followed by “DETECTED io-firmware”. To locate the software change, run the processor-only test below. The trace comparison deliberately returns a nonzero status at the first divergent instruction.

```
python3 lab.py fault firmware
python3 tools/checktrace.py build/fault-firmware/retire.csv
```

At retirement order 4, PC 0x10, ADD x6,x6,x7 became ADDI x6,x6,1. On the first iteration x7 contains one, so the instruction already differs while its arithmetic result still agrees. On later iterations the modified loop keeps adding one. A count of five iterations produces 0005. The common UART banner confirms that the two executions reached the same output code.

## Repeat the diagnosis on the second base

To try the mutated firmware on hardware, save the healthy BIN under a distinct name first. Each build of the same board and design reuses its output directory. From Ubuntu run the first two lines below. On a native Windows Vivado host run the last two instead, using the matching part. These examples use short shell variables so the image path is visible.

```
img=build/fault-io-firmware/firmware.hex
python3 lab.py build cu io --image "$img"
```

```
set IMG=build\fault-io-firmware\firmware.hex
py -3 lab.py build au35 io --image "%IMG%"
```

Stage the fault on the host that builds the image or copy the staged firmware.hex there. For a 50T, substitute au50. For a native Windows Cu build, substitute cu for au35 in the Windows command and use the OSS CAD Suite prompt. Load the resulting BIN, reset and repeat the UART and Right observations. Restore the baseline by rebuilding the same board and io target without --image and loading that BIN, or by loading your saved healthy image. The companion also supplies prebuilt/cu-io.bin for the Cu V2.

Disconnect power before moving the Io V2 to the other base. Load the matching baseline first. Record your actual readings for each stack. Include the base’s FPGA marking, image SHA-256, host architecture and serial port alongside this sheet.

| Bench observation | Cu V2 + Io V2 | Au V2 + Io V2 |
| --- | --- | --- |
| Walking one/zero, failures by bit | __________ | __________ |
| Held Center, then second press | __________ | __________ |
| Snapshot and subsequent live value | __________ | __________ |
| 1248 order, lamp strokes and points | __________ | __________ |
| UART and CPU digits, healthy / fault | __________ | __________ |

The companion’s evidence/io-v2 directory holds the simulated waveform, scan table, fault log and Cu route figures. Native x64 Linux and emulated ARM64 Linux tools passed the panel test and built Cu images meeting the 25 MHz constraint. The Au design reached Yosys 7-series synthesis. Its 76 pin assignments were checked for both FTG256 variants. Vivado routing, Windows USB operation and observations with a physical Io V2 remain bench checks.

## Hardware sources

- [Io V2](https://shop.alchitry.com/products/alchitry-io-v2)
- [Schematic](https://cdn.alchitry.com/docs/Io-V2/IoSchematic.pdf)
- [Io tutorial](https://alchitry.com/tutorials/starter/io-element/)
- [V2 connector map](https://github.com/alchitry/Alchitry-Labs-V2/blob/35f4f58886ee768bcf1e6e2510fe4ba1d2474d8b/src/main/resources/library/components/Constraints/io_v2.acf)
- [Cu pins](https://github.com/alchitry/Alchitry-Labs-V2/blob/35f4f58886ee768bcf1e6e2510fe4ba1d2474d8b/src/main/kotlin/com/alchitry/labs2/hardware/pinout/CuV2Pin.kt)
- [Au pins](https://github.com/alchitry/Alchitry-Labs-V2/blob/35f4f58886ee768bcf1e6e2510fe4ba1d2474d8b/src/main/kotlin/com/alchitry/labs2/hardware/pinout/AuV2Pin.kt)
- [XC7A35T FTG256](https://www.xilinx.com/support/packagefiles/a7packages/xc7a35tftg256pkg.txt)
- [XC7A50T FTG256](https://www.xilinx.com/support/packagefiles/a7packages/xc7a50tftg256pkg.txt)
