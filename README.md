# 8-bit SystemVerilog Microprocessor

**A staged microprocessor implementation featuring memory-mapped FPGA I/O, an extended XOR instruction set, and an eight-character decryption demonstration.**

Developed from the **ELEC1313 Digital Systems / D11 microprocessor laboratory** at the **University of Southampton**. The project starts with the university-provided processor and explores its operation and extension through three CPU stages, with additional SystemVerilog testbenches and reproducible simulation results.

> **Verification status:** The baseline and extended processor programs described below passed their respective **Icarus Verilog simulations**. The photographs and video document an **earlier laboratory implementation** on the Terasic DE1-SoC; the later XOR/decryption extensions have **not** been tested on the physical FPGA board.

<p align="center">
  <img src="images/hardware/fpga-board-running.JPG" alt="Terasic DE1-SoC FPGA board displaying 02 during the original laboratory" width="520">
</p>

## Highlights

- **8-bit datapath**, with **3-bit opcodes** and **5-bit instruction operands**.
- Fetch/execute control, program counter, instruction register, data register, ALU, and separate instruction/data memories.
- Three development stages: **CPU1** (baseline), **CPU2** (memory-mapped switch input and addition), **CPU3** (extended XOR-capable processor).
- Memory-mapped switches at **address 31** and two seven-segment display digits at **address 30**.
- Extended instruction support for both **direct-memory XOR (`XOR`)** and **immediate XOR (`XORI`)**.
- Eight-character XOR decryption and reversible encryption/decryption tests, including the D11 ciphertext **`oiytmmvk`**.
- Automated checks with **Icarus Verilog** and waveforms inspected using **Surfer**.

## CPU architecture

The CPU is built from small SystemVerilog modules for the program counter, instruction memory, instruction register, decoder, ALU/data register, data memory, input buffer, output register, and seven-segment decoders. The decoder sequences each instruction through **fetch** and **execute** phases.

<p align="center">
  <img src="images/architecture/cpu3-architecture.png" alt="Functional CPU3 architecture showing the instruction path, ALU, data memory, switches and seven-segment output" width="510">
</p>

*Functional datapath overview, not a post-synthesis or gate-level schematic.*

### Instruction format

An instruction is one 8-bit word:

```text
  7       5 4           0
 +---------+-------------+
 | opcode  |   operand   |
 +---------+-------------+
   3 bits      5 bits
```

### Instruction set

| Opcode | Instruction | Operation |
|:---:|---|---|
| `000` | `LOAD` | Load a value from the addressed data memory / mapped input. |
| `001` | `STORE` | Write the data register to the addressed memory / mapped display. |
| `010` | `ADD` | Add a value read from data memory. |
| `011` | `SUB` | Subtract a value read from data memory. |
| `100` | `BNE` | Branch if the zero flag indicates a nonzero result. |
| `101` | `ADDI` | Add the immediate operand. |
| `110` | `XOR` | XOR with a value read from data memory (**CPU3 extension**). |
| `111` | `XORI` | XOR with the immediate operand (**additional CPU3 extension**). |

The baseline opcode header contains the first six instructions; the extended header supplies the full eight-opcode set. `XORI` was added for the original sequential-XOR experiment, whereas **direct-mode `XOR`** is the instruction introduced for the D11 extension.

### Memory-mapped I/O

| Address | Use |
|:---:|---|
| `0`–`28` | General-purpose data memory; the decryption program uses `0`–`7` for ciphertext and `8`–`15` for results. |
| `29` (`0x1D`) | Temporary storage / XOR key in the demo programs. |
| `30` (`0x1E`) | Write-only mapped output to the two seven-segment digits. |
| `31` (`0x1F`) | Read input from the FPGA slide switches. |

For a mapped switch read, the CPU selects `Sdata` instead of data-memory `Mdata`. A write to address 30 updates the display register, whose upper and lower nibbles feed the two seven-segment decoders.

## Repository layout

```text
FPGA-Microprocessor-SystemVerilog/
├── rtl/
│   ├── baseline/
│   │   ├── alu.sv
│   │   ├── decoder.sv
│   │   ├── imem.sv
│   │   └── opcodes.svh
│   ├── extended/
│   │   ├── alu2.sv
│   │   ├── decoder2.sv
│   │   ├── opcodes.svh
│   │   ├── imem2.sv                 # Original XORI sequence
│   │   ├── imem_xor_test.sv        # Direct-mode XOR example
│   │   ├── imem_decrypt.sv         # Eight-character XOR program
│   │   └── dmem_decrypt.sv         # Initialised ciphertext memory
│   ├── stages/
│   │   ├── cpu1.sv
│   │   ├── cpu2.sv
│   │   ├── cpu3.sv
│   │   └── imem_cpu2.sv
│   └── common/
│       ├── buffer.sv
│       ├── dmem.sv
│       ├── ir.sv
│       ├── pc.sv
│       ├── register.sv
│       └── sevenseg.sv
├── testbench/
│   ├── test_cpu1.sv
│   ├── test_cpu2.sv
│   ├── test_cpu3.sv
│   ├── test_cpu3_xor.sv
│   ├── test_cpu3_decrypt.sv
│   └── test_cpu3_roundtrip.sv
├── scripts/
│   └── find_xor_key.py
├── images/
│   ├── architecture/
│   │   └── cpu3-architecture.png
│   ├── hardware/
│   │   ├── fpga-board-running.JPG
│   │   ├── fpga-board-zoomout.jpeg
│   │   └── fpga-clock-demo.MOV
│   └── simulations/
│       ├── cpu2-validation.png
│       ├── cpu3-xor-operation.png
│       └── cpu3-final-result.png
├── doc/
│   └── DE1_SoC_User_Manual(3).pdf # Terasic board reference
├── build/                       # Generated files; do not commit
└── README.md
```

> **Important:** Some differently named source files declare the **same module name**: `alu.sv`/`alu2.sv` both declare `alu`; `decoder.sv`/`decoder2.sv` declare `decoder`; the various `imem*.sv` programs used for CPU3 declare `imem`; and `dmem.sv`/`dmem_decrypt.sv` declare `dmem`. **Compile only the appropriate version of each module**, not every `.sv` file at once.

## Reproduce the simulations

### Requirements

- [Icarus Verilog](https://steveicarus.github.io/iverilog/) (`iverilog` and `vvp`) with SystemVerilog support.
- macOS, Linux, or another environment with a compatible simulator.
- Optional: [Surfer](https://surfer-project.org/) to inspect generated `.vcd` waveforms.

On macOS with Homebrew:

```sh
brew install icarus-verilog surfer
```

Run all commands below **from the repository root**, after creating the output folder:

```sh
mkdir -p build
```

### CPU1 — Baseline processor

```sh
iverilog -g2012 -s test_cpu1 -I rtl/baseline -o build/cpu1_sim \
  rtl/stages/cpu1.sv \
  rtl/baseline/alu.sv rtl/baseline/decoder.sv rtl/baseline/imem.sv \
  rtl/common/*.sv testbench/test_cpu1.sv
vvp build/cpu1_sim
```

Expected final display reading in the provided test: **`04`**.

### CPU2 — Switch input and addition

```sh
iverilog -g2012 -s test_cpu2 -I rtl/baseline -o build/cpu2_sim \
  rtl/stages/cpu2.sv rtl/stages/imem_cpu2.sv \
  rtl/baseline/alu.sv rtl/baseline/decoder.sv \
  rtl/common/*.sv testbench/test_cpu2.sv
vvp build/cpu2_sim
```

Expected result: **`PASS: 3 + 5 = 8`**.

### CPU3 — Original XORI sequence

```sh
iverilog -g2012 -s test_cpu3 -I rtl/extended -o build/cpu3_sim \
  rtl/stages/cpu3.sv \
  rtl/extended/alu2.sv rtl/extended/decoder2.sv rtl/extended/imem2.sv \
  rtl/common/*.sv testbench/test_cpu3.sv
vvp build/cpu3_sim
```

Expected result: **`PASS: CPU3 XORI sequence = 0D`**. This program performs eight successive XORI operations on **one input value**; it is distinct from the eight-character decryption program.

### CPU3 — Direct-mode XOR

```sh
iverilog -g2012 -s test_cpu3_xor -I rtl/extended -o build/cpu3_xor_sim \
  rtl/stages/cpu3.sv \
  rtl/extended/alu2.sv rtl/extended/decoder2.sv \
  rtl/extended/imem_xor_test.sv \
  rtl/common/*.sv testbench/test_cpu3_xor.sv
vvp build/cpu3_xor_sim
```

Expected result: **`PASS: CPU3 direct-mode XOR = 1A`** (`0x15 XOR 0x0F = 0x1A`).

### CPU3 — Eight-character decryption

This test uses **`dmem_decrypt.sv`**, which initialises the ciphertext in the data-memory module itself. Do **not** include `rtl/common/dmem.sv` in the same build.

```sh
iverilog -g2012 -s test_cpu3_decrypt -I rtl/extended -o build/cpu3_decrypt_sim \
  rtl/stages/cpu3.sv \
  rtl/extended/alu2.sv rtl/extended/decoder2.sv \
  rtl/extended/imem_decrypt.sv rtl/extended/dmem_decrypt.sv \
  rtl/common/buffer.sv rtl/common/ir.sv rtl/common/pc.sv \
  rtl/common/register.sv rtl/common/sevenseg.sv \
  testbench/test_cpu3_decrypt.sv
vvp build/cpu3_decrypt_sim
```

Expected result: **`PASS: All 8 XOR decryptions verified`**. If the testbench includes the supplied VCD dump block, it also writes `build/cpu3_decrypt.vcd`.

### CPU3 — Encryption/decryption round-trip

The round-trip test uses **the regular `dmem.sv`** and preloads test vectors from the testbench so it can run the instruction program twice.

```sh
iverilog -g2012 -s test_cpu3_roundtrip -I rtl/extended -o build/cpu3_roundtrip_sim \
  rtl/stages/cpu3.sv \
  rtl/extended/alu2.sv rtl/extended/decoder2.sv rtl/extended/imem_decrypt.sv \
  rtl/common/*.sv testbench/test_cpu3_roundtrip.sv
vvp build/cpu3_roundtrip_sim
```

Expected result: **`PASS: XOR encryption-decryption round-trip`**.

Icarus Verilog may print nonfatal `always_comb`/constant-select or `unique case` warnings for these course-derived modules. The tests' **final assertions and output values**, rather than the absence of all warnings, determine whether the demonstrated cases pass.

## Results

| Simulation | Observed result | Status |
|---|---|:---:|
| CPU1 baseline | Display advances to `0x04` at 360 ns | Passed |
| CPU2 mapped switch addition | `3 + 5 = 8` | Passed |
| CPU3 XORI sequence | Final value `0x0D` | Passed |
| CPU3 direct-mode XOR | `0x15 XOR 0x0F = 0x1A` | Passed |
| Eight-character decryption | All eight output codes match the key-10 reference | Passed |
| Initialised ciphertext memory | Decryption succeeds without testbench preloading | Passed |
| XOR round-trip | Encrypting the decrypted codes recovers the ciphertext | Passed |

These results reflect the supplied simulation runs and testbench assertions; they do not constitute exhaustive instruction verification, synthesis timing analysis, or testing of the latest code on the board.

### CPU2: switch-input addition

The following waveform shows CPU2 calculating `3 + 5` and writing **`0x08`** to mapped display address `0x1E`.

![CPU2 simulation: memory-mapped addition, with digits changing to 08](images/simulations/cpu2-validation.png)

### CPU3: direct-memory XOR

The CPU3 waveform shows `ALU_xor` asserted for an XOR instruction. With ciphertext `0x0F` and the key `0x0A`, the ALU produces **`0x05`**, which is then stored to the next result address.

![CPU3 XOR execution waveform: ALU_xor, Wdata, Daddress and WE](images/simulations/cpu3-xor-operation.png)

### CPU3: completed decryption

The end-of-program waveform shows a write to mapped output address `0x1E` and `digits` changing from unknown (`XX`) to **`0x01`**, representing the final decrypted character `a`.

![CPU3 decryption waveform: final display value 01](images/simulations/cpu3-final-result.png)

## XOR decryption challenge

The D11 example uses the eight-character ciphertext **`oiytmmvk`**. Testing all 32 possible five-bit XOR keys identified **decimal 10 (`01010`)**, producing the meaningful short address **`ecs.gg/a`**.

```text
Ciphertext:    o i y t m m v k
Encoded:      15 9 25 20 13 13 22 11
Key:          10 10 10 10 10 10 10 10
XOR output:    5 3 19 30  7  7 28  1
Decoded:       e c s  .  g  g  /  a
```

The five-bit alphabet used by the key-search script maps `a`–`z` to `1`–`26`, `@` to `0`, and punctuation to the remaining codes (`[` = 27, `/` = 28, `]` = 29, `.` = 30, `_` = 31).

The same key can reverse the transformation:

```text
(ciphertext XOR key) XOR key = ciphertext
```

The round-trip test confirms this property by decrypting all eight values and re-encrypting them to recover **`oiytmmvk`**. The web address is the **decrypted text**, not a claim that its destination is currently live.

## Original DE1-SoC laboratory demonstration

The original processor was exercised on the **Terasic DE1-SoC (Cyclone V SoC FPGA)** in the university laboratory. The photographs show the earlier hardware revision and an active two-digit seven-segment display.

<p align="center">
  <img src="images/hardware/fpga-board-zoomout.jpeg" alt="Original DE1-SoC laboratory setup with USB and power connected" width="500">
</p>

<details>
<summary>Closer view of the running board</summary>

<p align="center">
  <img src="images/hardware/fpga-board-running.JPG" alt="Closer view of the original DE1-SoC board displaying 02" width="430">
</p>

</details>

### Push-button and display demonstration

**[Watch the original FPGA lab video (MOV)](images/hardware/fpga-clock-demo.MOV)** — shows the push-button being used and the seven-segment value changing. GitHub may offer a download instead of inline playback for `.MOV` files.

> The photographs and video are from an **earlier board-based implementation**. The expanded XOR instructions, eight-character decryption program, and round-trip tests were subsequently **verified in simulation**; the latest version has **not** been programmed onto the DE1-SoC for a new hardware test.

## Board reference documentation

The repository includes the manufacturer's **[Terasic DE1-SoC User Manual (PDF)](doc/DE1_SoC_User_Manual%283%29.pdf)** in the `doc/` folder. It is a hardware reference, not project-authored documentation. It covers the Cyclone V SoC development board, board configuration, peripherals, and pin assignments. For this processor, the most relevant sections are **3.6.1** (push-buttons and slide switches) and **3.6.2** (seven-segment displays).

The manual remains the intellectual property of its publisher; check redistribution permissions if making the repository public.

## Notes and limitations

- The instruction and data memories have **32 addressable locations** with the default 8-bit instruction/word width and 3-bit opcode width.
- The separate instruction-memory test programs are selected **at compile time**, rather than all coexisting inside one synthesized CPU image.
- The ciphertext initialisation in `dmem_decrypt.sv` has been tested in simulation; its FPGA synthesis and board behaviour have not been checked in this repository.
- Early display register values can appear as `XX` in waveforms until the program first writes to address 30; the later defined output is what the decryption test checks.
- The documentation and code are intended for educational purposes and technical demonstration.

## Attribution

The starting microprocessor modules and original author headers are credited to **Mark Zwolinski**, School of Electronics and Computer Science, **University of Southampton**. This repository documents subsequent coursework-based modifications, additional instruction-memory programs, self-checking tests, decryption examples, simulation tooling, and visualisation.

Original attribution headers have been retained in the university-derived source files. Before publicly redistributing university-provided teaching materials or complete exercise solutions, check the applicable course and institutional sharing permissions.
