# Obtaining and installing the tools

**Need** Windows 11 and an internet connection  
**Produce** A configured terminal and first VCD  
**Check** Find PASS logic 1024 input combinations.


Run these commands from the folder containing lab.py unless a command changes the directory. The book’s opening primers introduce electronics and waveforms.

Get the companion from [DumpAnalysis/FPGA-Book](https://github.com/DumpAnalysis/FPGA-Book). Use the clone command in the Windows or WSL2 instructions below. In a browser, choose **Code → Download ZIP** and extract `FPGA-Book-main`. You can rename this directory `fpga-labs` to use the paths in this guide. A separate edition ZIP supplied with the book already contains `fpga-labs`. The project root is the directory containing `lab.py`, `rtl` and `.vscode`.

Install Python, VS Code and the suite, then run `sim logic`. Its PASS line establishes the simulator works before you connect a board. On an x64 Windows 11 laptop, choose native Windows or Ubuntu in WSL2. On a Windows 11 ARM64 laptop, use Windows Arm64 VS Code and ARM64 Ubuntu in WSL2.

## Choose the installation you need

| Experiment | Software to obtain | Where it runs |
| --- | --- | --- |
| First simulation and waveform | Python 3.10 or newer, VS Code and OSS CAD Suite. The suite supplies Icarus Verilog, its vvp runtime and GTKWave. | Windows x64 or WSL2 Ubuntu on x64 or ARM64 |
| iCEstick or Cu V2 bitstream | Yosys, nextpnr-ice40 and Project IceStorm's icepack from that same suite. | All three, with the matching archive |
| iCEstick programming | IceStorm's iceprog and access to the board's USB programming interface. | Windows x64 or either WSL2 host with usbipd-win |
| Cu V2 or Au V2 programming | Alchitry Labs V2 with its Alchitry Loader. | Windows x64 with the board connected |
| Au V2 implementation | AMD Vivado with Artix-7 device support. Yosys in the suite also teaches 7-series synthesis. | Native x64 Windows for Vivado |
| Serial terminal | pySerial with its port listing and miniterm. | Whichever host owns the USB device |
| Formal proof | SBY, Yosys, yosys-smtbmc and the Z3 solver from the suite. | Ubuntu in either WSL2. Native Windows x64 also ships these tools. |
| Rebuild and inspect RISC-V firmware | Bare-metal GNU RISC-V GCC and binutils. Add GDB for offline symbolic inspection. | Ubuntu on either CPU, or xPack on Windows x64 |

CAD means computer-aided design. Here the “design” is a circuit. Each program consumes a named file or observation and produces the next one. The ready-made RISC-V program and the PicoRV32 Verilog source are already in the companion. Running the CPU simulation uses the same tools as the first logic test. Appendix D also names LLVM and CVC, which were used for independent editorial checks. Their installation appears at the end of this chapter.

Ubuntu 24.04, Python 3.13 for native Windows and the dated suite define a reproducible installation baseline. Record the versions your terminal actually runs when comparing outputs.

## Install VS Code on Windows and choose your terminal

Open Windows Settings, System, About and read System type. An x64-based processor can use the native Windows and x64 WSL2 instructions. An ARM-based processor uses the ARM64 WSL2 instructions. WSL2 uses the host CPU for the Ubuntu installation in this chapter. An Intel or AMD x64 laptop uses the x64 archive even when the FPGA will contain a RISC-V processor.

On the VS Code download page, choose the Windows User Installer that matches System type, x64 or Arm64. Add Code to PATH if offered and reopen your terminal. The native x64 labs also use Windows Python. Install the Python install manager from the Windows download page or Microsoft Store, then run the checks below in Command Prompt. For a WSL-only lab, use Ubuntu’s Python, install the WSL extension below and continue at “Install Ubuntu in WSL2”.

[VS Code installers](https://code.visualstudio.com/download)   /   [Python for Windows](https://www.python.org/downloads/windows/)

```
py install 3.13
py -3 --version
py -3 -c "import struct; print(8*struct.calcsize('P'))"
code --version
```

The third command should print 64. An older Windows Python launcher also understands py -3, but may interpret “install” as a script filename. If the version and bitness checks already pass, proceed. If they fail, open the install manager installed above and follow its setup prompts. For command lookup use where.exe py in PowerShell or where py in Command Prompt. A successful Python launch in one shell is more informative than the presence of a Start menu icon.

VS Code's built-in terminal and task runner are sufficient to build this project. For Python breakpoints in Chapter 4, install the Microsoft Python and Python Debugger extensions from the Extensions view. For WSL, install Microsoft's WSL extension in the Windows editor. These are also available by exact identifier from a new Windows terminal.

```
code --install-extension ms-vscode-remote.remote-wsl
code --install-extension ms-python.python
code --install-extension ms-python.debugpy
```

When editing in WSL, the Extensions view offers “Install in WSL” for extensions that run beside the project. Install the Python extensions there for a WSL debugging session and choose the Linux interpreter with Python: Select Interpreter. The WSL extension opens a remote editor window using the Windows application.

## Install the native Windows x64 OSS CAD Suite

This chapter uses the 27 November 2026 release for all three environments. Its Windows x64 asset is a compressed tar archive named oss-cad-suite-windows-x64-20261127.tgz. Save it in your Windows Downloads folder. In Command Prompt type the commands below. Windows 11 supplies tar.exe. The hash printed by certutil should match all 64 hexadecimal digits shown after the commands. The hash identifies this particular downloaded archive. Historical experimental results and tool versions for this book are recorded separately in Appendix D.

[Windows x64 archive](https://github.com/YosysHQ/oss-cad-suite-build/releases/download/2026-11-27/oss-cad-suite-windows-x64-20261127.tgz)   /   [Dated release and assets](https://github.com/YosysHQ/oss-cad-suite-build/releases/tag/2026-11-27)

```
cd /d "%USERPROFILE%\Downloads"
certutil -hashfile oss-cad-suite-windows-x64-20261127.tgz SHA256
if not exist C:\eda mkdir C:\eda
tar.exe -xzf oss-cad-suite-windows-x64-20261127.tgz -C C:\eda
```

Expected Windows archive SHA-256, shown on one line.

```
8435163512f480f80225c2b2ff5ba20dfcaef084f2ca9ca54216cb575ede11b8
```

Check for C:\eda\oss-cad-suite\environment.bat and its bin directory. If you choose a different release, expand its Assets list and use the extraction method for the actual filename. Older Windows .exe archives are self-extractors. A .zip can be opened with Extract All. Source code archives contain the recipes for building the suite. If Explorer shows oss-cad-suite twice, set OSS_CAD_ROOT to the inner folder containing the activation script.

[All release assets](https://github.com/YosysHQ/oss-cad-suite-build/releases)   /   [Publisher's installation guide](https://github.com/YosysHQ/oss-cad-suite-build#installation)

For a new clone in Windows Command Prompt, install [Git for Windows](https://git-scm.com/install/windows), open a new prompt and run the first block below. If you already extracted the edition ZIP into C:\fpga, skip to the second block. For GitHub’s ZIP, rename the extracted folder containing `lab.py` from `FPGA-Book-main` to `fpga-labs`.

```bat
if not exist C:\fpga mkdir C:\fpga
cd /d C:\fpga
git clone https://github.com/DumpAnalysis/FPGA-Book.git fpga-labs
```

Activate the suite and run the first lab in that same Command Prompt.

```
cd /d C:\fpga\fpga-labs
call C:\eda\oss-cad-suite\environment.bat
where yosys
yosys -V
py -3 tools\check_install.py sim
py -3 lab.py sim logic
```

The check prints the paths found for iverilog and vvp. The experiment should print PASS logic 1024 input combinations. Inspect build\sim-logic\compile.log and run.log. The simulation also writes wave.vcd, a Value Change Dump recording signal transitions. Open it with the program below. In GTKWave select the tb scope, add the signals op, a, b, y and c, and zoom to fit the whole run. Chapter 7 explains the test.

```
gtkwave build\sim-logic\wave.vcd
```

For PowerShell use the dot, followed by a space, then the activation path. A new shell needs activation again. Alternatively, run start.bat from the extracted suite to open an activated Command Prompt. If you used a different root, set OSS_CAD_ROOT before launching VS Code, following Chapter 4.

```
. C:\eda\oss-cad-suite\environment.ps1
Get-Command yosys
py -3 lab.py sim tick
```

## Install Ubuntu in WSL2

On either Windows CPU, open PowerShell as administrator and list the available distributions. The commands below use Ubuntu-24.04, the package baseline for this chapter. On a laptop with an existing Ubuntu distribution, use the name printed by wsl --list --verbose and check that its VERSION column is 2. For a new installation, complete any requested restart, launch Ubuntu, and choose a Linux username and password.

[Microsoft WSL installation](https://learn.microsoft.com/en-us/windows/wsl/install)

```
wsl --list --online
wsl --install -d Ubuntu-24.04
wsl --update
wsl --list --verbose
wsl -d Ubuntu-24.04
```

For an existing version-1 distribution the Windows command wsl --set-version Ubuntu-24.04 2 converts that named distribution. If setup reports that the virtual machine cannot start, check that hardware virtualization is enabled in the laptop firmware and the Windows Virtual Machine Platform feature is active. On a managed laptop use the organization's normal procedure for enabling those features.

In Ubuntu, uname -m identifies the Linux machine architecture and dpkg reports the architecture of installed packages. On x64 the pair is x86_64 and amd64. On ARM64 it is aarch64 and arm64. The VERSION value 2 in the Windows distribution list identifies WSL2. Create the project and tool directories under your Linux home.

```
uname -m
dpkg --print-architecture
sudo apt update
sudo apt install python3 unzip file git
python3 --version
mkdir -p ~/Downloads ~/tools ~/src
```

For a new working copy in either Ubuntu architecture, use the commands below. For an existing edition download, copy its `fpga-labs` folder under `~/src`. For a GitHub ZIP, copy `FPGA-Book-main` there and rename it `fpga-labs`.

```bash
cd ~/src
git clone https://github.com/DumpAnalysis/FPGA-Book.git fpga-labs
ls fpga-labs/lab.py
```

In Windows Explorer the following address opens your Linux home. Substitute your distribution name and username. Copy the matching Linux tool archive into Downloads.

```
\\wsl.localhost\Ubuntu-24.04\home\USER
```

## Choose the x64 or ARM64 WSL2 archive

Download the Linux archive for the CPU pair you observed. The following Bash blocks select the filename and expected SHA-256 for the 27 November release. Run only the block for your CPU. If using another release, substitute its filename and digest together.

[Linux x64 archive](https://github.com/YosysHQ/oss-cad-suite-build/releases/download/2026-11-27/oss-cad-suite-linux-x64-20261127.tgz)   /   [Linux ARM64 archive](https://github.com/YosysHQ/oss-cad-suite-build/releases/download/2026-11-27/oss-cad-suite-linux-arm64-20261127.tgz)   /   [Published SHA-256 digests](https://api.github.com/repos/YosysHQ/oss-cad-suite-build/releases/tags/2026-11-27)

For x86_64 / amd64, set these two variables.

```
archive=oss-cad-suite-linux-x64-20261127.tgz
digest=b107706a42cf3691b15cf8dcc98ce657815c6f978f764ddd8ac4ebf89411df15
```

For aarch64 / arm64, set these two variables.

```
archive=oss-cad-suite-linux-arm64-20261127.tgz
digest=16945784d677c0826afb1f8c4cb66d38665cd275dd4ff89e64816fc8b930edf7
```

From this point the commands are shared. In the same Bash terminal, verify the downloaded archive and extract it only if the digest matches. Use a fresh tools directory if a different suite is already installed. A successful check prints the archive name followed by OK.

```
cd ~/Downloads
printf '%s  %s\n' "$digest" "$archive" | sha256sum -c - &&
  tar -xzf "$archive" -C ~/tools
```

After a successful extraction, activate the suite and run the first test. Look for PASS logic 1024 input combinations and build/sim-logic/wave.vcd.

```
source ~/tools/oss-cad-suite/environment
cd ~/src/fpga-labs
command -v yosys iverilog vvp
python3 tools/check_install.py sim
python3 lab.py sim logic
code .
```

Activation places the suite’s bin and py3bin near the front of PATH. In the checked native Linux x64 run, python3 resolved to oss-cad-suite/py3bin/python3, version 3.11.6. In your activated shell run command -v python3 and read the Python path printed by tools/check_install.py. Ubuntu installs python3-serial for /usr/bin/python3. Use that interpreter for miniterm.

VS Code opens a WSL window for the named distribution. Its first connection installs the editor server in Ubuntu. In Terminal, Run Task, choose “FPGA: simulate all”. A task in the WSL window uses the Linux project and suite. A local x64 Windows window uses its Windows working copy.

## Verify an ARM64 lab from simulator to FPGA image

In the WSL window’s integrated terminal, confirm that both the shell and the selected FPGA tools belong to Ubuntu. The suite’s bin/yosys is a shell launcher. For this release the executable it starts is libexec/yosys. The file command below should identify that executable as a 64-bit ARM aarch64 ELF. Then execute it to check that the loader and libraries also work.

```
uname -m
command -v yosys
file -L ~/tools/oss-cad-suite/libexec/yosys
yosys -V
```

Use the supplied assembly image for the next run. The simulated processor sums five numbers, writes 0F to the LEDs and sends the bytes 4F 4B 0A. The checker should report 47 retirements. Build a Cu V2 blink image and hash it so you can identify the file again on the programming laptop.

```
cd ~/src/fpga-labs
python3 lab.py sim soc
python3 lab.py build cu blink
sha256sum build/cu-blink/design.bin
```

With the 27 November suite, two seed-1 builds on each platform produced 45 packed logic cells against the 25 MHz target. Native Linux x64 reported 154.37 MHz and emulated Linux ARM64 reported 151.91 MHz. Both platforms reported Yosys revision `f960e9729` and nextpnr revision `b4faf934`. Routing either mapped netlist with the x64 executable reproduced the first image. Routing either with the ARM64 executable reproduced the second. Both packers agreed on each routed design. [Commands, digests and crossover results](evidence/cu-blink-recheck.md).

If the shell finds yosys but starting it gives “Exec format error”, compare uname -m with the file result. An x86-64 executable on an aarch64 system points to the wrong archive or PATH. If command -v finds no launcher, source the environment in this terminal. If the ELF matches but reports a missing loader or library, check the extraction and Ubuntu release before changing the RTL.

## Confirm synthesis and proof without a board

Synthesis maps the digital design to FPGA resources. Placement and routing assign physical locations and connections. A packer encodes the result into a bitstream. A formal proof explores states allowed by a model and its assumptions. SBY (SymbiYosys) manages the proof task. The yosys-smtbmc backend asks Z3 to solve the resulting logical conditions. These programs come in the tool archive. Run the following in the activated Ubuntu project folder. The native Windows x64 archive also ships sby.exe, yosys-smtbmc.exe and z3.exe. Try the same formal checks in its activated Command Prompt with py -3. Native Windows proof execution is an open platform check. [1, 9, 16]

```
python3 tools/check_install.py ice40
python3 lab.py build icestick blink
python3 tools/check_install.py formal
python3 lab.py formal
```

For the first build, look for build/icestick-blink/design.bin and route.log. For formal, both build/formal-tick/prove/status and build/formal-tick/cover/status should begin with PASS. The first is a proved safety property, the second a reachable example. A command lookup alone cannot establish that the solver can run. Use the functional test in the same shell. Read the matching run-prove.log or run-cover.log for a failing subprocess or solver.

GTKWave opens an existing VCD. On Windows 11 an updated WSL2 installation can display Linux graphical applications through WSLg. If the Ubuntu simulator passes and the viewer cannot open a display, run wsl --update in Windows and restart WSL after saving open work. The VCD can also be copied to the x64 laptop and opened in its Windows GTKWave installation. That tests the viewer independently of HDL and USB.

[Microsoft WSL graphical applications](https://learn.microsoft.com/en-us/windows/wsl/tutorials/gui-apps)

## Connect a board and install its programming tools

For an iCEstick, first connect the board to a USB data port and watch which entries appear in Device Manager. Use one board for this identification. In an activated x64 Windows Command Prompt, run the two commands below. The second asks the programmer to read the flash identification. It can interrupt the running FPGA design while accessing the flash, but does not replace its contents. A plausible flash ID is evidence that the programmer reached the chip. Chapter 6 introduces the separate write operation.

```
py -3 tools\check_install.py iceprog
iceprog -t
```

If Windows sees the iCEstick but iceprog reports that it cannot open the FTDI device, choose where the programmer will run. You can attach the board to WSL as described below. For native x64 Windows use with a libusb-based iceprog, identify the iCEstick's programming interface A, shown as Interface 0 on Windows. In Device Manager record its hardware ID, current driver and the separately listed serial interface. Download Zadig from the project site, open Options, List All Devices, select that exact programming interface, choose WinUSB, apply the change and reconnect. Run iceprog -t again. The FTDI UART on interface B keeps its serial driver. If you cannot identify interface A uniquely, use the WSL procedure.

[Zadig download](https://zadig.akeo.ie/)   /   [iCEstick Windows interface note](https://github.com/sylefeb/fpga-binutils)

For Cu V2 and Au V2, use the x64 Windows laptop for Alchitry Loader V2. Open the Alchitry Labs download page. Under Version 2 choose the stable Windows release or its linked Microsoft Store app. Install it and open Alchitry Loader V2 from the installed applications or Labs launcher. Plug in one Alchitry board using a USB-C data cable. Confirm that the loader's board selector shows that model. Its Windows path supports FTDI's D2XX driver. If Windows reports a missing FTDI driver, use Windows Update or FTDI's official Windows x64 driver package and reconnect. The driver packages are linked below. A virtual COM port (VCP) presents the serial channel to terminal software. Leave the Alchitry interfaces under the driver appropriate to the loader.

[Alchitry Labs V2 stable downloads](https://alchitry.com/alchitry-labs/)   /   [Alchitry Loader V2](https://alchitry.com/news/alchitry-loader-v2/)   /   [FTDI drivers](https://ftdichip.com/drivers/)

The loader can use a BIN made by the book's tools. For a first Cu V2 load choose the Cu blink image and the flash action. For Au V2 the RAM action allows a temporary load before choosing whether to use flash. A flash operation changes which design boots next time. Select the exact board and follow Chapter 6 when ready to program it. Merely listing the board and opening a file are useful installation checks.

## Install pySerial and find the correct port

On Windows, use the same Python launcher for both installation and execution. List ports once with the board unplugged and again after connecting it. Substitute the new COM name for COM7 in this example. The serial beacon project sends the letter U repeatedly at 115200 bits/s with eight data bits, no parity and one stop bit. Miniterm's defaults are suitable for this framing. Ctrl+] exits miniterm. A valid port on a board still running blink can remain silent.

```
py -3 -m pip install pyserial
py -3 -m serial.tools.list_ports -v
py -3 -m serial.tools.miniterm COM7 115200
```

In Ubuntu install the distribution package. The explicit interpreter selects the Ubuntu Python that owns it, even when the CAD suite is active. Use the port reported by the listing in place of /dev/ttyUSB1. Close other serial monitors first.

```
sudo apt install python3-serial usbutils
/usr/bin/python3 -m serial.tools.list_ports -v
/usr/bin/python3 -m serial.tools.miniterm /dev/ttyUSB1 115200
```

For a Cu build made in ARM64 WSL2, copy build/cu-blink/design.bin to the x64 Windows laptop, connect the Cu V2 there and open that BIN in Alchitry Loader. Compare the Linux SHA-256 with Get-FileHash on the copied file before selecting Flash. The Alchitry Labs 2.0.63 Linux download is labeled AMD64. A USB device attached to WSL belongs to that WSL host until detached.

## Give WSL direct USB access when you need it

Microsoft supports usbipd-win on x64 and ARM64 Windows. Install it on the laptop physically connected to the board when a Linux program needs direct USB access. Open PowerShell, run the WinGet command below and finish its installer. Keep an Ubuntu shell running. In an administrator PowerShell list the devices and bind the bus ID for the board. Use the ID that appears on your machine in place of 2-4. The attach command can run in an ordinary PowerShell after binding. This sequence uses usbipd-win 5 or newer.

[Microsoft USB instructions and installer options](https://learn.microsoft.com/en-us/windows/wsl/connect-usb)

```
winget install --interactive --exact dorssel.usbipd-win
usbipd --version
usbipd list
usbipd bind --busid 2-4
usbipd attach --wsl --busid 2-4
```

In Ubuntu run lsusb and the port listing above. For an iCEstick run iceprog -t in the activated suite. A listed device followed by “permission denied” distinguishes Linux access rights from USB enumeration. For a serial node, inspect ls -l /dev/ttyUSB1 and id. If the node belongs to dialout and your account lacks that group, run sudo usermod -aG dialout "$USER" and start a fresh login before retrying. Access to the programming interface uses USB-device permissions. Follow the Project IceStorm udev guidance for the matching FTDI device. Reattach after a WSL restart. Finish in Windows with usbipd detach --busid 2-4 to return both interfaces to Windows.

## Install Vivado for a physical Au V2 build

The Au V2 uses an Artix-7 FPGA. The book uses Yosys for open synthesis and an x64 Windows installation of AMD Vivado for placement, routing and bitstream generation. A reproducible installer choice is Vivado ML Standard Edition 2025.2, which lists both XC7A35T and XC7A50T. On AMD's Vivado downloads page choose the archive for 2025.2 and select the Windows self-extracting web installer. Sign in to AMD if the download asks. Choose Vivado, its Standard edition, and the 7 Series Artix-7 device files. Review the installer's disk-space estimate and note the install root. The Lab Edition contains programming/debug tools and cannot produce the implementation used here.

[AMD Vivado 2025.2 downloads](https://www.amd.com/en/support/downloads/adaptive-socs-and-fpgas/development-tools/2025-2.html)   /   [2025.2 installation guide](https://docs.amd.com/r/2025.2-English/ug973-vivado-release-notes-install-license/Installer-Download-Options)   /   [Supported host CPUs](https://docs.amd.com/r/2025.2-English/ug973-vivado-release-notes-install-license/Supported-Operating-Systems)

Edition names and licensing changed in 2026. If you choose a current release, consult its device and licensing table before installing. AMD's 2026 BASIC tier requires a valid free annual license file. The 2025.2 Standard instructions above use that release's licensing rules. An installer can finish and the tool can print its version while an implementation still fails for a device-support or licensing reason.

In the Windows Start menu open the version's Vivado Tcl Shell. At the Tcl prompt enter the following. Both queries should print the exact part name. An empty result identifies missing Artix-7 device support. Return to the AMD installer to add the family.

```
get_parts -quiet xc7a35tftg256-2
get_parts -quiet xc7a50tftg256-2
exit
```

For the Python build use Windows Command Prompt. Locate the installed Vivado settings64.bat using Explorer. Copy its full path, put it in quotes after call, and check where vivado and vivado -version in that same shell. For example, if the full path is C:\AMDDesignTools\2025.2\Vivado\settings64.bat, use the lines below. Substitute the real settings path and select au50 instead of au35 if your FPGA is a 50T. A generated design.bin in build\au35-blink establishes that implementation ran for that part.

```
call "C:\AMDDesignTools\2025.2\Vivado\settings64.bat"
where vivado
vivado -version
cd /d C:\fpga\fpga-labs
py -3 tools\check_install.py au
py -3 lab.py build au35 blink
```

## Install a RISC-V compiler and debugger

The compiler runs on the laptop’s CPU, either x64 or ARM64. It generates RV32I instructions for the soft processor. In Ubuntu the bare-metal compiler is named riscv64-unknown-elf-gcc on both hosts. The build selects -march=rv32i and -mabi=ilp32 to generate 32-bit code. The linker script, startup code and PicoRV32 source are included.

In Ubuntu run the following inside the project. Ubuntu 24.04 supplies the bare-metal compiler and binary utilities for both amd64 and arm64. Apt selects the host build. If apt reports “Unable to locate package”, inspect the release in /etc/os-release, check that the Ubuntu universe repository is enabled for it and run sudo apt update. gdb-multiarch supplies the optional debugger for Chapter 26.

[Ubuntu ARM64 RISC-V compiler](https://packages.ubuntu.com/noble/arm64/gcc-riscv64-unknown-elf)   /   [Ubuntu ARM64 target binutils](https://packages.ubuntu.com/noble/arm64/binutils-riscv64-unknown-elf)

```
sudo apt update
sudo apt install gcc-riscv64-unknown-elf binutils-riscv64-unknown-elf
sudo apt install gdb-multiarch
python3 tools/check_install.py firmware
python3 firmware/build.py asm
riscv64-unknown-elf-readelf -h build/firmware-asm/image.elf
```

The ELF class should be ELF32 and the machine RISC-V. The build checks the 256 assembly words against the supplied baseline. For C, use python3 firmware/build.py c. Chapter 17's Bash wrapper calls the same builder. To verify the debugger offline, open gdb-multiarch build/firmware-c/image.elf and type info address main, then quit. No hardware debug probe is required to inspect symbols in a file.

GNU ld can warn that image.elf has a LOAD segment with RWX permissions. The linker script puts instructions and writable data in one on-chip RAM region. Check the exit status, ELF and memory image. With the Ubuntu 24.04 packages, the reviewer observed the warning on successful assembly and C builds.

On native x64 Windows, use the manual installation on the xPack GNU RISC-V Embedded GCC site. Download the win32-x64 ZIP and extract it. In Explorer find the bin folder containing riscv-none-elf-gcc.exe. For these examples arrange the extracted tool directory as C:\eda\riscv with bin immediately below it. Alternatively use the full actual bin path in the set command. Activate the Windows CAD suite first, then, in the same Command Prompt, run the following from C:\fpga\fpga-labs.

[xPack manual installation](https://xpack-dev-tools.github.io/riscv-none-elf-gcc-xpack/docs/install/)   /   [Windows x64 release archives](https://github.com/xpack-dev-tools/riscv-none-elf-gcc-xpack/releases)

```
set "PATH=C:\eda\riscv\bin;%PATH%"
set "CROSS_COMPILE=riscv-none-elf-"
where riscv-none-elf-gcc
py -3 tools\check_install.py firmware
py -3 firmware\build.py asm
py -3 firmware\build.py c
py -3 lab.py sim soc --image build\firmware-c\firmware.hex
```

The final simulation should report the LED and UART check passing. Keep CROSS_COMPILE set for the Chapter 26 source-line tool in that shell. The xPack debugger, when present, is riscv-none-elf-gdb. Run it against the same ELF and use the same GDB commands as in Ubuntu. The reference CPU provides instruction traces in simulation and serial output on the board. A live GDB connection would require a separate debug implementation.

## Optional tools behind the published cross-checks

The routine labs use Icarus and GNU. To examine a second assembler in Ubuntu 24.04, install the distribution's LLVM suite. LLVM's assembler can emit a RISC-V object, LLD can link it and llvm-objcopy can extract its program bytes. The numbered LLVM 18 packages below are an obtainable example for Ubuntu 24.04. Appendix D records the distinct LLVM version used to produce the supplied evidence.

```
sudo apt install llvm-18 lld-18
llvm-mc-18 --version
ld.lld-18 --version
llvm-objcopy-18 --version
```

For the optional CVC comparison use an x86-64 Linux host or x64 WSL2. The mirror documents that build. ARM64 readers can run the Icarus regression and compare its retirements with the supplied reference CSV. Obtain Git, a system compiler, Make and the zlib development headers in Ubuntu. Review the CVC license in the repository. From a separate tools directory obtain the source and build its 64-bit target. Make leaves the executable under build64. Use its full path or add that directory to your shell's PATH.

```
sudo apt install git build-essential zlib1g-dev
cd ~/tools
git clone https://github.com/cambridgehackers/open-src-cvc.git
cd open-src-cvc/src
make cvc64
../build64/cvc64 -h
```

The shared Verilog source and an independent checker are what make a simulator comparison informative. Building this optional historical simulator is a separate task from installing the supported reader workflow. If it fails, capture the first compiler error and the compiler version. All exercises in the main chapters remain available through the Icarus installation above.

## Diagnose an installation from its first failed step

| First failed check | Evidence to collect before changing anything |
| --- | --- |
| Python reports that lab.py is missing | Show the present directory and its files. Open the project folder that directly contains lab.py. |
| where or command -v finds no FPGA compiler | Locate the suite's activation file and bin directory. Activate the suite in the terminal that will launch the lab. |
| Ubuntu reports an executable format or loader error | Compare uname -m and the executable in libexec with file -L. Choose linux-arm64 for aarch64 and linux-x64 for x86_64. Then run yosys -V. |
| Python runs but miniterm cannot import serial | Check which interpreter launched it. On Ubuntu invoke /usr/bin/python3 for the distribution's python3-serial package. |
| No FPGA task is listed in VS Code | Open the directory containing .vscode/tasks.json. Read the window's local or WSL connection indicator. |
| The Au tool opens but get_parts prints nothing | Inspect the installed Artix-7 device family. Part lookup tests device installation independently of the USB cable. |
| The simulator passes and the board is absent | Record what changes in Device Manager or lsusb when you reconnect. Check for a data-capable cable and which host owns USB. |

## Record the first successful run

Keep four facts with your first waveform. Record the host and architecture, the dated suite asset, the path and version of the simulator, and the PASS line from sim logic. When comparing hosts, check the test result and the actual signal values at a chosen simulated time. The VCD creation date and the absolute source paths can differ. If one shell cannot reproduce the other, tools/check_install.py identifies which executables its PATH selected. The companion's SETUP.md keeps the download links beside the commands for use at the keyboard.

## Alchitry Io V2 on Cu V2 and Au V2

The [Io V2 workbook](IO_V2.md) uses the Icarus simulation and GTKWave installation above. For Cu, also install the iCE40 build tools. For Au, select Artix-7 device support in the x64 Vivado installation. Use the x64 Alchitry Loader for the matching BIN. No V2 expansion board is needed to run the simulation. For the bench exercises, unplug all power before moving the Io V2 between the two base boards.

A Git checkout of this revision writes `tools/task.cmd` with Windows CRLF line endings. If a browser-extracted copy gives a task-launch error, run `py -3 lab.py sim all` in the activated Windows Command Prompt to check the simulator directly. The separate edition ZIP includes the CRLF launcher.
