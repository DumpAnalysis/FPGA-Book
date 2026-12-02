# Cu V2 blink across the two Linux builds of OSS CAD Suite

Checked 1 December 2026 using companion commit `3c9b68f10ca8d955ca01adb166225c89af0bae77`. Native Linux x86-64 ran the x64 tools. QEMU user-mode 7.2.22 on that same machine ran the AArch64 Linux executables. Host Python invoked the original `lab.py`. For ARM64 the suite shell launchers dispatched their original ELF loader and tool binary through QEMU. The inputs, project path, 25 MHz clock constraint, HX8K/CB132 device, PCF and seed 1 were held fixed. This is a Linux tool experiment. The estimates below describe timing under the routing model.

## Dated tool identities

Archive | SHA-256
--- | ---
`oss-cad-suite-linux-x64-20261127.tgz` | `b107706a42cf3691b15cf8dcc98ce657815c6f978f764ddd8ac4ebf89411df15`
`oss-cad-suite-linux-arm64-20261127.tgz` | `16945784d677c0826afb1f8c4cb66d38665cd275dd4ff89e64816fc8b930edf7`

Both archives reported Yosys 0.71+134, revision `f960e9729`, and nextpnr-ice40 0.11.1-132, revision `b4faf934`. The Yosys version strings identify Clang 21.1.8 on x64 and GNU g++ 15.2.0 on AArch64. Those strings describe the synthesis executables. They do not determine the reason for the routing difference. [Dated release](https://github.com/YosysHQ/oss-cad-suite-build/releases/tag/2026-11-27).

## Two complete builds per architecture

Run `python3 lab.py build cu blink` twice, copying `net.json`, `design.asc`, `route.json` and `design.bin` from `build/cu-blink` after each run. Both repetitions on each platform produced identical copies of the corresponding netlist, ASC and BIN. Every build used 45 of 7,680 logic cells and wrote 135,100 bytes. The two BINs reproduced the earlier records in [the x64 table](suite-20261127-x64/implementation.csv) and [the ARM64 log](arm64-checks.txt).

## Send each netlist through each router

Mapped netlist | nextpnr executable | Reported Fmax, MHz | Routed design and packed image
--- | --- | ---: | ---
x64 Yosys | x64 | 154.368622 | X
ARM64 Yosys | x64 | 154.368622 | X
x64 Yosys | ARM64 | 151.906418 | A
ARM64 Yosys | ARM64 | 151.906418 | A

The x64 router produced X from either mapped netlist. The ARM64 router produced A from either. For each of the two crossed routes, we then packed the same ASC separately with x64 and ARM64 icepack. The two packers produced identical BINs for a given ASC. The observed image and timing divergence therefore follows the place-and-route executable under these test conditions. Its internal cause is undetermined. Neither result measures the oscillator or the board’s maximum working frequency.

Artifact | X, SHA-256 | A, SHA-256
--- | --- | ---
`design.asc` | `1951544fdf940c7f79b5b0d5eb5d0ace4a67a44835041067bf0e4f8e6126f825` | `3b2dae1bcc7f5f15353965628223b054dd7ab275bbc1fd0d7fb37033f60fc1ba`
`design.bin` | `ef102f4a539f72552885aaa5caa999cff2fb6a051a07433b5a6dc20facf04a39` | `5a7312a91f088889c5831fbaab2bf353459a8d8c96c0f7fd100d0391a0745398`

The x64 mapped netlist SHA-256 was `b228efe87e714830eba5310d7c129efdec099f2fe7f688bce458b459e493ae29`. The ARM64 netlist SHA-256 was `3ddfe99fbc4265a33bfed1134fc09418c61036a43a161829aa269cb8ff6c9d36`. Mapped JSON contains source paths and generator metadata. Your raw JSON digest can change with the installation path. The crossover above holds each input file byte-for-byte fixed while switching router.

## Repeat the crossover

In each Linux tool environment, activate that architecture’s suite. Copy the two saved `net.json` files from the complete builds into a fresh comparison directory as `x64.json` and `arm64.json`. Set `PROJECT` to an absolute path to the companion root. The following Bash commands route both inputs with the currently active executable. Keep the two environments’ comparison directories separate.

```bash
PROJECT=~/src/fpga-labs
for input in x64 arm64; do
  nextpnr-ice40 --hx8k --package cb132 --json "$input.json" \
    --pcf "$PROJECT/boards/cu.pcf" --freq 25 --seed 1 \
    --asc "$input.asc" --report "$input-report.json" || break
  icepack "$input.asc" "$input.bin" || break
  sha256sum "$input.asc" "$input.bin"
done
```

For the independent packing check, take one generated ASC to each environment, verify its SHA-256 after copying, and run `icepack shared.asc shared.bin`. Compare the output digests and read the `fmax` entry for `design_core.clk` in the corresponding router report.

## Cu SoC and Io V2 controls

- Cu SoC also ran from `lab.py build cu soc` on both tool architectures in this follow-up. Both reported 72.811996 MHz and 3,554 logic cells. Both images had SHA-256 `3e422ef4de9c8fc32f826c408d850edf44b5c0367cf5d0ea105e32006406cbc5`.
- Cu Io V2 also ran from `lab.py build cu io` on both tool architectures in this follow-up. Both reported 69.165855 MHz and 3,910 logic cells. Both images had SHA-256 `0899e8204592df59f2c90957b723c8f0cba4bd8cfeedb165edb0060b3913eaf5`.

These two designs agreed across the two archives. The reproduced Cu blink difference applies to the measured target and seed. Programming and board observations belong in the bench record.
