# DSD-FPGA — Digital System Design Foundation (Labs 01 – 05)

[![RTL Simulation CI](https://github.com/khoanguyen8386/DSD-FPGA/actions/workflows/ci-sim.yml/badge.svg)](https://github.com/khoanguyen8386/DSD-FPGA/actions/workflows/ci-sim.yml)
![Verilog-2005](https://img.shields.io/badge/HDL-Verilog--2005%20%7C%20VHDL--2008-0F172A?style=flat-square)
![Target FPGA](https://img.shields.io/badge/FPGA-Terasic%20DE2--115%20(EP4CE115F29C7)-1D4ED8?style=flat-square)
![EDA Tools](https://img.shields.io/badge/EDA-Quartus%20Prime%2020.1%20%7C%20ModelSim%20%7C%20Icarus%20Verilog-0891B2?style=flat-square)
![Progress](https://img.shields.io/badge/Series-5%20%2F%205%20Foundation%20Labs%20Published-10B981?style=flat-square)
![License](https://img.shields.io/badge/License-MIT-64748B?style=flat-square)

Foundational RTL design, self-checking verification, and FPGA implementation series for **Digital System Design (`EE091IU`)** — covering combinational logic, sequential VHDL/Verilog systems, 53 gate-level circuits, 32-bit datapath blocks, and a complete **Single-Cycle MIPS32 processor** with MMIO on **Terasic DE2-115 (`EP4CE115F29C7`)**.

> **Looking for the advanced Multi-Cycle & Pipelined CPU projects?**  
> Labs 06–08 have been promoted into **3 standalone processor repositories** below so each architecture can be developed, verified, and showcased independently.

---

## Foundation Labs Overview (`5 / 5` Published)

| Lab | Topic | Key Modules & Verified Results | Status |
| :---: | :--- | :--- | :---: |
| **01** | [**Basic Combinational Logic Circuits**](Lab01_Combinational_Logic/README.md) | Logic gates, Half/Full Adder, 4-bit Ripple Carry Adder, 2:1 / 4:1 / 16:1 MUX (`7` DE2-115 projects + real board GIFs) | ✅ **Published** *(Complete)* |
| **02** | [**Arithmetic, Sequential Logic & VHDL-2008**](Lab02_Arithmetic_Sequential_VHDL/README.md) | 4-bit ALU (`2,048/2,048` vectors), Latch vs. FF, `MM:SS` Stopwatch, Knight-Rider/LFSR (period `255`), Mixed Verilog/VHDL-2008 (`6/6` Quartus builds, up to `191.06 MHz`, **6 real DE2-115 demos**) | ✅ **Published** *(Complete)* |
| **03** | [**Gate-Level Digital Design**](Lab03_Gate_Level_Design/README.md) | `53` pure gate-level Verilog circuits (`A1–G2`: 4-bit CLA, Array Multiplier, 4-bit ALU, Master-Slave DFF, `74194`, Moore/Mealy FSM, Accumulator) • **`58/58` TBs PASS** • `12` waveforms & logs | ✅ **Published** *(Complete)* |
| **04** | [**32-bit MIPS CPU Building Blocks**](Lab04_CPU_Building_Blocks/README.md) | `13` RTL modules (PC, IMEM, RF, 32-bit ALU, DMEM, Fetch & R-Type Datapath) + `10` DE2-115 wrappers • **`12/12` TBs PASS** • Quartus `115 LEs`, **`214.22 MHz`** (`TNS = 0 ns`) • **`5` real DE2-115 photos** | ✅ **Published** *(Complete)* |
| **05** | [**Single-Cycle MIPS Processor**](Lab05_SingleCycle_MIPS/README.md) | Base MIPS + `bne`/`ori` + Bonus ISA (`andi`, `slti`, `lui`, `jal`, `jr`, MMIO `0xF8`/`0xFC`) • **`25/25` logs PASS** • Quartus `5,602` / `6,366` LEs (`51.01 MHz`) | ✅ **Published** *(Kit photos pending)* |

---

## Standalone Processor Repositories (Advanced Architectures)

Each advanced processor from the course is maintained in its own dedicated repository with independent GitHub Actions CI, Quartus DE2-115 builds, and verification suites:

| Repository | Architecture & Highlights | Synthesis (`DE2-115`) |
| :--- | :--- | :---: |
| [**`MIPS32-MultiCycle-FPGA`**](https://github.com/khoanguyen8386/MIPS32-MultiCycle-FPGA) | **32-Bit Multi-Cycle MIPS Processor** — Shared ALU & memory, `12-state` → `15-state` Moore FSM (`bne` + `ori`), `100%` FSM coverage, `4/4` mutation tests | `4,932` / `4,946 LEs` • **`237.53 MHz`** |
| [**`MIPS32-Pipelined-CPU`**](https://github.com/khoanguyen8386/MIPS32-Pipelined-CPU) | **5-Stage Pipelined MIPS32 CPU** — Full EX/ID forwarding, load-use & branch stalls, early ID branch (`2.82×` cycle speedup), **`9/9` fault injection** | `2,969 LEs` • **`237.14 MHz`** |
| [**`RISCV-RV32I-Pipelined-FPGA`**](https://github.com/khoanguyen8386/RISCV-RV32I-Pipelined-FPGA) | **5-Stage Pipelined RISC-V (`RV32I`) CPU** — Base + `bne`/`jalr` extensions, **`200` constrained-random programs** (`avg CPI 1.112`), **`18/18` mutants killed** | `3,657 LEs` • **`250.25 MHz`** |

---

## Verified Highlights Across Labs 01 – 05

| Metric / Milestone | Lab 01 | Lab 02 | Lab 03 | Lab 04 | Lab 05 |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Design Style** | Dataflow & Structural Verilog | Synchronous RTL + Mixed **VHDL-2008** | Pure Gate-Level Primitives (`A1–G2`) | Modular 32-bit MIPS Datapath (`13` RTL + `10` wrappers) | Single-Cycle MIPS + `exp6` (`bne`/`ori`) + `bonus` (MMIO) |
| **Simulation Verification** | MUX testbenches (`tb_mux21/41/16to1`) | ModelSim `0 errors` (`2,048` ALU vectors, LFSR `255`) | **`58 / 58` testbenches PASS** (`0 errors`) | **`12 / 12` testbenches PASS** (`1,004` adder + `512` mux + `10` board TBs) | **`25 / 25` simulation logs PASS** (`fib` 119 inst + `tb_bonus`) |
| **Quartus 20.1 (DE2-115)** | `7 / 7` projects synthesized | `6 / 6` revisions (`141–219 LEs`, **`191.06 MHz`** max) | Simulation-only gate-level verification | `115 LEs` (< 1%), **`214.22 MHz`** Slow 85°C (`TNS = 0 ns`) | `5,602` LEs (Base) / `6,366` LEs (Bonus, `51.01 MHz`) |
| **Evidence Included** | `7` real DE2-115 hardware GIFs | **`2` DE2-115 photos + `4` live board GIFs** + `7` GTKWave/Quartus screenshots | `12` GTKWave & Terminal PASS screenshots | **`5` DE2-115 photos** + `4` GTKWave waveforms + `lab4.qpf` / `DE2_115` pinouts | `2` Quartus DE2-115 projects (`quartus/` + `quartus_bonus/`) |

---

## Standards, Automated Verification & References

* **Automated Cloud Verification:** Every push to `main` triggers [`.github/workflows/ci-sim.yml`](.github/workflows/ci-sim.yml) on GitHub-hosted Linux runners (`iverilog` + `ghdl`), independently re-compiling and checking all published testbenches.
* **Architecture & ISA References:**
  * D. M. Harris & S. L. Harris, *Digital Design and Computer Architecture* (MIPS & RISC-V Editions)
  * *Terasic DE2-115 User Manual* & *Intel Cyclone IV Device Handbook (`EP4CE115F29C7`)*

---

## Author

* **Lương Khúc Khoa Nguyên** (`ITITIU24039`) — School of Computer Science & Engineering, International University (VNU-HCM)
