# Independent Linux x64 build with the installation chapter’s suite

The 2026-11-27 Linux x64 archive was downloaded from the YosysHQ release and its SHA-256 verified before execution. The digest is b107706a42cf3691b15cf8dcc98ce657815c6f978f764ddd8ac4ebf89411df15. The host ran Linux x86-64 directly. Windows executables and WSL integration were not run.

- **implementation.csv** records all eight seed-1 routes with exact version-specific image hashes, the comparison hash of each distributed reference image and byte-level identity. Eight JSON files are the actual nextpnr reports from those runs, with the temporary source-directory prefix removed for readability. A hash checks the copy of one image. A fresh implementation also depends on synthesis, mapping and routing.
- **checks.txt** records simulation, mutations, gate comparison, SBY proof and cover, failing proof, constraint experiments, an independent panel inversion and the five Au synthesis checks. Synthesis does not exercise the Vivado constraints or operate an Au board.
- **lint.log**, **implicit.log** and **draw.log** give the results of the three source inspection exercises. Run them with tools/inspect_rtl.py. **cu-soc-route-excerpt.txt** contains the intermediate and final achieved frequencies from the same route.
- **fabric.vcd**, **fabric-timing.png** and **fabric-edges.csv** accompany the Chapter 16 timing figure. The CSV gives the settled binary controls immediately before each listed rising edge and the registered ready value immediately afterward. For the two UART writes, sim/fabric_tb.v polls ready on falling edges at 140 and 550 ns. The synchronous master completes those writes on rising edges at 145 and 555 ns.
- The seven board-configuration settings in **au-properties.txt** are an extracted Tcl comparison with the pinned Alchitry builder. Vendor device checking, flash boot, physical I/O and timing closure on Au require Vivado and hardware.

**tick-view.png** is an annotated crop from a real GTKWave session using the tick VCD and bundled save file. All twelve saved signal lists were loaded with their corresponding VCD on native Linux x64.

**board-locators.md** documents the visual and assembly evidence used for the Chapter 5 locator figure.

The [Cu blink crossover](../cu-blink-recheck.md) compares this release’s x64 and ARM64 place-and-route executables with both synthesized netlists.
