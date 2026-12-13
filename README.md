# DSD-FPGA — Digital System Design & FPGA Processor Portfolio

Hands-on RTL design, verification, and FPGA implementation projects for **Digital System Design (`EE091IU`)**, progressing from basic combinational logic gates up to **Single-Cycle, Multi-Cycle, and 5-Stage Pipelined MIPS & RISC-V (`RV32I`) processors** on FPGA.

* **Target FPGA Board:** Terasic **DE2-115** (`Intel Cyclone IV E — EP4CE115F29C7`, 50 MHz)
* **HDLs & Verification:** Verilog-2005, VHDL-2008, Self-Checking Testbenches, Python Golden Models
* **EDA Toolchain:** Intel Quartus Prime Lite 20.1.1, Icarus Verilog (`iverilog` / `vvp`), ModelSim-Intel FPGA, GTKWave

---

## Project Roadmap & Progress

Projects are being organized and published progressively (**RTL + Testbenches + Quartus Prime DE2-115 projects first**, followed by physical DE2-115 hardware verification photos).

| Lab | Topic | Key Modules & Features | Status |
| :---: | :--- | :--- | :---: |
| **01** | [**Basic Combinational Logic Circuits**](Lab01_Combinational_Logic/README.md) | Logic gates, Half/Full Adder, 4-bit Ripple Carry Adder, 2:1 / 4:1 / 16:1 MUX | ✅ **Published** *(RTL + Quartus + Board GIFs)* |
| **02** | **Arithmetic, Sequential Logic & VHDL-2008** | 4-bit ALU, Shift Register, Stopwatch `00–59`, Knight-Rider/LFSR, VHDL BCD Counter | ⏳ *Upcoming* |
| **03** | **Gate-Level Digital Design** | 53 structural Verilog circuits (`A1–G4`) & 58 self-checking testbenches | ⏳ *Upcoming* |
| **04** | **32-bit MIPS CPU Building Blocks** | PC, IMEM, Register File, 32-bit ALU, DMEM, Fetch & R-Type Datapath | ⏳ *Upcoming* |
| **05** | **Single-Cycle MIPS Processor** | Base RV/MIPS core + `bne`/`ori` + Bonus ISA (`andi`, `slti`, `lui`, `jal`, `jr`, MMIO) | ⏳ *Upcoming* |
| **06** | **Multi-Cycle MIPS Processor** | Shared ALU/Memory 12-state → 15-state Moore FSM (`bne` + `ori`) | ⏳ *Upcoming* |
| **07** | **5-Stage Pipelined MIPS Processor** | Forwarding, Load-Use & Branch Stalls, Early ID Branch, 9/9 Fault Injection | ⏳ *Upcoming* |
| **08** | **5-Stage Pipelined RISC-V (`RV32I`) Processor** | Full RV32I pipeline + `bne`/`jalr`, 200 Random Tests, 18/18 Mutants Killed | ⏳ *Upcoming* |

---

## Repository Conventions

* **Tracked:** Synthesisable RTL (`.v`, `.vhd`), testbenches (`tb_*.v`), assembly/hex memory files (`.asm`, `.s`, `.dat`, `.hex`), and clean Quartus Prime project files (`.qpf`, `.qsf`, `.sdc`).
* **Ignored (`.gitignore`):** Build outputs and simulation temporaries (`db/`, `incremental_db/`, `output_files/`, `*.sof`, `*.vcd`, `*.vvp`, `*.qws`, `*.rpt`).

---

## Author

* **Lương Khúc Khoa Nguyên** (`ITITIU24039`) — School of Computer Science & Engineering, International University (VNU-HCM)
