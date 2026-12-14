# Lab 03 — Gate-Level Design & Simulation of Digital Circuits (53 Exercises / 58 Testbenches)

> [← Back to Main Portfolio](../README.md)

**Language:** Pure Gate-Level Verilog (built-in primitives & hierarchical structural instantiation)  
**Tools:** Icarus Verilog (`iverilog` / `vvp`), GTKWave  
**Scope:** 53 circuits (54 design files including `G1_lab1_fixed.v`) verified across **58 self-checking testbenches** with `0 errors`.

---

## Coverage Summary Across Parts A – G

| Part | Topic | Exercises | Testbenches | Representative Modules Built from Gates |
| :---: | :--- | :---: | :---: | :--- |
| **A** | Logic Gates & Boolean Algebra | `A1` – `A8` (8) | 8 | 3-input gates, Universal NAND/NOR, NAND-NAND / NOR-NOR forms, Majority + UDP, Parity, Tri-state bus |
| **B** | Arithmetic Circuits | `B1` – `B12` (12) | 13 | 5-NAND HA, 9-NAND FA, Subtractor, 4/8-bit RCA, Add/Sub with overflow, **4-bit CLA**, Comparator, 2×2 & 4×4 Array Multipliers, BCD Adder |
| **C** | Routing, Decoders & ALU | `C1` – `C12` (12) | 16 | 2:1 / 4:1 / 8:1 / 16:1 Mux trees, 1:4 Demux, 2:4 / 3:8 / 4:16 Decoders, Priority Encoder, 7-Seg, Binary↔Gray, Barrel Shifter, **4-bit Gate-Level ALU** |
| **D** | Latches & Flip-Flops | `D1` – `D5` (5) | 5 | NOR/NAND SR Latch, Gated D Latch, **Master-Slave DFF**, 6-NAND Edge-Triggered DFF w/ Clear & Preset, JK & T FFs |
| **E** | Registers & Counters | `E1` – `E11` (11) | 11 | 4-bit Load Reg, SIPO, **74194 Universal Shift Register**, Ripple/Sync/Mod-8/BCD/Ring/Johnson/Gray Counters, 4-bit LFSR |
| **F** | Gate-Level FSMs | `F1` – `F3` (3) | 3 | **Moore `101` Sequence Detector**, Mealy Sequence Detector, 8-bit Serial Adder |
| **G** | Debugging & Capstone | `G1` – `G2` (2) | 2 | **G1:** Debugged 5 buggy Lab 1 modules (`G1_lab1_fixed.v`) • **G2:** **4-bit Accumulator Datapath** |

---

## Exercise G1 — Root-Cause Debugging Summary (`design/G1_lab1_fixed.v`)

| Module | Bug(s) Identified in `G1_lab1_buggy.v` | Fix Applied |
| :--- | :--- | :--- |
| `full_adder_STRU` | Port typo/case mismatch (`Cum` vs `Sum`, lowercase vs uppercase) & carry gate `or g5(Carry, x, y)` | Corrected port list and changed carry gate to `or g5(Carry, z, y)` |
| `full_adder_BH1` | Missing `module`/`endmodule`; `case (A \| B \| Cin)` collapsed 3 inputs into 1-bit OR | Added keywords; fixed selector to 3-bit concatenation `case ({A, B, Cin})` |
| `mux41beh_v1` | Swapped `s[0]`/`s[1]` priority, bitwise `&`, non-blocking `<=` in combinational `always` | Fixed `s[1]`/`s[0]` order, logical `&&`, and blocking `=` assignments |
| `allgate_BH` | Illegal procedural `assign` statements inside `always @(*)` | Replaced with direct blocking assignments |
| `lab1_ex1` | Missing 7th output port (`LEDG[6]`) on `allgate_BH` instantiation | Connected all 7 outputs `LEDG[6:0]` and tied `LEDG[7] = 1'b0` |

---

## Representative GTKWave & Terminal Verification Evidence

### Exercise B7 — 4-Bit Carry-Lookahead Adder (CLA)
![B7 Wave](assets/fig01_B7_wave.png)
![B7 Log](assets/fig02_B7_log.png)

### Exercise C12 — 4-Bit Gate-Level ALU
![C12 Wave](assets/fig03_C12_wave.png)
![C12 Log](assets/fig04_C12_log.png)

### Exercise D3 — Master-Slave D Flip-Flop vs. Gated D Latch
![D3 Wave](assets/fig05_D3_wave.png)
![D3 Log](assets/fig06_D3_log.png)

### Exercise E3 — 4-Bit Universal Shift Register (74194)
![E3 Wave](assets/fig07_E3_wave.png)
![E3 Log](assets/fig08_E3_log.png)

### Exercise F1 — Moore Sequence Detector (`101`)
![F1 Wave](assets/fig09_F1_wave.png)
![F1 Log](assets/fig10_F1_log.png)

### Exercise G2 — Capstone 4-Bit Accumulator Datapath
![G2 Wave](assets/fig11_G2_wave.png)
![G2 Log](assets/fig12_G2_log.png)

---

## How to Reproduce

```bash
# Run all 58 gate-level testbenches (Git Bash / WSL / Linux)
./run.sh

# Or compile & simulate a single exercise (e.g., B7 or G2) in PowerShell
iverilog -g2005 -o B7.vvp design/B7_cla4.v tb/tb_B7.v
vvp B7.vvp
gtkwave tb_B7.vcd
```
