# Recorded evidence
The original eleven RTL regressions and four isolated mutations were run on Linux x86-64 with native Icarus Verilog 13.0 and cross-checked with OSS CVC 7.00b after Icarus preprocessing. Results agreed. The included VCDs and default retirement files are from Icarus. The baseline reference model matches 47 retired instructions. The faulty firmware first differs at order 4, PC 0x10, while register data first differs at order 7.

Yosys 0.71, nextpnr-ice40 0.11.1 and IceStorm produced the seven matching iCE40 images in prebuilt. implementation.csv records seed, actual tool clock entry, Fmax estimate, packed resources, file size and SHA256. reports contains routed JSON and logs, with workspace prefixes shortened in plain-text logs. The Cu SoC was also routed at three additional seeds. The isolated oversized HX1K CPU experiment has its capacity failure in reports. Four original Yosys 7-series Au mappings produced synthesis summaries. The Io V2 addition brought the total to five. Board-specific Au Vivado implementation was not run.

The selected tick was also compared with its mapped iCE40 netlist for 100 sample points. SBY v0.71-7-gb21f778 and Z3 5.4.2 completed the safety proof, pulse cover and intentional failing case. Both formal witnesses are included. Check the base-case failure and the healthy cover separately.

The assembly image was assembled by LLVM 19 and independently rebuilt with GNU RISC-V GCC 14.4.0 and binutils. Both gave the same 68 instruction bytes and padded word file. The 132-byte GNU C program passed the LED and UART test as a custom image. firmware-asm.elf and firmware-c.elf contain debug information for their respective captures. The C source location, register allocation and PCs refer to this build.

The Io V2 test and its firmware mutation extend the Icarus totals to twelve tests and five faults. The CVC comparison covers the original eleven tests and four faults.

Native Windows and WSL2 were not executed here. There were no connected physical boards or vendor Vivado runs. The VCDs represent simulated digital values. The route estimates describe analyzed implementations, not electrical bench measurements. Keep board acceptance records with the image that generated them.

For the expanded installation chapter, the cross-platform Python firmware builder and its Bash entry point were exercised under Linux x86-64. The assembly word image matched the checked-in baseline, and the C image passed the processor simulation. The PATH checks report executable locations without touching USB or changing the host.

The separate [ARM64 checks](arm64-checks.txt) used the 27 November 2026 Linux ARM64 release under QEMU user-mode emulation on x86-64 Linux. It records which tests passed, which bitstreams were rebuilt and how the ARM64-hosted RISC-V firmware was verified. Windows-on-Arm, the WSL2 integration and physical devices are reader-side checks.

The separate [Io V2 evidence](io-v2/README.md) covers the additional panel regression, the panel firmware mutation, Cu builds on two host architectures and an Au 7-series synthesis. It identifies the matching Cu reference BIN and the waveform behind the chapter figures.

[Installed Linux x64 suite and review experiments](suite-20261127-x64/README.md) records all eight native builds, the per-board SHA-256 comparisons and the additional source inspection exercises.

[Cu blink with both Linux tool archives](cu-blink-recheck.md) compares the two routers, repeats the same seed and cross-checks both packers.
