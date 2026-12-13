# Lab 01 — Basic Combinational Logic Circuits on DE2-115

> [← Back to Main Portfolio](../README.md)

**Target Hardware:** Terasic DE2-115 (`Intel Cyclone IV E EP4CE115F29C7`)  
**Tools:** Intel Quartus Prime 20.1 Lite, Icarus Verilog (`iverilog` / `vvp`), GTKWave  
**Focus:** Dataflow, Behavioral, and Structural Verilog modeling of foundational combinational blocks validated on physical FPGA hardware.

---

## Summary of Experiments

| Experiment | Folder | Circuit Implemented | Modeling Styles | Physical Demo |
| :---: | :--- | :--- | :--- | :---: |
| **Ex 1** | `DSD_lab1_ex/` | All Basic Logic Gates (AND, OR, NOT, NAND, NOR, XOR, XNOR) | Dataflow | `all_gate.gif` |
| **Ex 2** | `DSD_lab1_ex2/` | 1-Bit Half Adder | Dataflow, Behavioral, Structural | `half_adder.gif` |
| **Ex 3** | `DSD_lab1_ex3/` | 1-Bit Full Adder | Dataflow, Behavioral, Structural | `full_adder.gif` |
| **Ex 4** | `DSD_lab1_ex4/` | 4-Bit Ripple-Carry Adder (RCA) | Hierarchical Structural (4 × FA) | `ripple_carry_adder.gif` |
| **Ex 5** | `DSD_lab1_ex5/` | 2:1 Multiplexer + Self-Checking Testbench | Dataflow, Behavioral, Structural | `mux2to1.gif` |
| **Ex 6** | `DSD_lab1_ex6/` | 4:1 Multiplexer + Testbench | Dataflow, Behavioral, Structural | `mux4to1.gif` |
| **Ex 7** | `DSD_lab1_ex7/` | 16:1 Multiplexer + Testbench | Structural Tree (5 × 4:1 Mux) | `mux16to1.gif` |

---

## Hardware Implementations & Demonstrations (Terasic DE2-115)

### Experiment 1: Basic Logic Gates
![all_gate](assets/all_gate.gif)
* **Inputs:** `SW[1]` (`a`), `SW[2]` (`b`)
* **Outputs (`LEDG`):** `LEDG[5]` = AND, `LEDG[4]` = OR, `LEDG[3]` = NOT `a`, `LEDG[2]` = NAND, `LEDG[1]` = NOR, `LEDG[0]` = XOR.

### Experiment 2: 1-Bit Half Adder
![half_adder](assets/half_adder.gif)
* **Logic:** `Sum = A ^ B`, `Cout = A & B`, mapped to switches and LEDs.

### Experiment 3: 1-Bit Full Adder
![full_adder](assets/full_adder.gif)
* **Logic:** `Sum = A ^ B ^ Cin`, `Cout = (A & B) | (B & Cin) | (A & Cin)`.

### Experiment 4: 4-Bit Ripple-Carry Adder (Structural)
![ripple_carry_adder](assets/ripple_carry_adder.gif)
* **Architecture:** Four 1-bit Full Adders cascaded structurally (`A[3:0] + B[3:0] + Cin -> {Cout, S[3:0]}`).

### Experiment 5: 2:1 Multiplexer
![mux2to1](assets/mux2to1.gif)
* **Logic:** `y = sel ? i1 : i0` — verified in simulation (`tb_mux21.v`) and on DE2-115 switches/LEDs.

### Experiment 6: 4:1 Multiplexer
![mux4to1](assets/mux4to1.gif)
* **Logic:** 4 data lines `i[3:0]` selected by 2-bit `s[1:0]` — verified in simulation (`tb_mux41.v`) and on hardware.

### Experiment 7: 16:1 Multiplexer (Hierarchical Structural Tree)
![mux16to1](assets/mux16to1.gif)
* **Architecture:** Built hierarchically using **five 4:1 MUX instances** (`4` first-stage muxes controlled by `S[1:0]` feeding `1` second-stage mux controlled by `S[3:2]`).
