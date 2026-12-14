# Lab 04 — Building Blocks of a 32-Bit MIPS Single-Cycle Processor

> [← Back to Main Portfolio](../README.md)

**Target Hardware:** Terasic DE2-115 (`Intel Cyclone IV E EP4CE115F29C7`, 50 MHz)  
**Tools:** Intel Quartus Prime 20.1 Lite, Icarus Verilog (`iverilog -g2005 -Wall`), GTKWave, Python (`mipsasm.py`)

---

## Architecture Overview (10 Datapath Building Blocks)

Lab 04 builds and independently verifies every fundamental datapath component required to construct a 32-bit MIPS microprocessor, along with 10 DE2-115 board top-level wrappers (`board/lab4_e1_top.v` → `lab4_e10_top.v`):

```mermaid
flowchart LR
    PC["flopenr #(32)<br/>PC Register"] --> ADD4["adder (+4)"]
    ADD4 --> PC
    PC -->|"PC[7:2]"| IMEM["imem<br/>64×32 ROM"]
    IMEM -->|"rs, rt, rd"| RF["regfile<br/>32×32 ($0=0)"]
    IMEM -->|"imm[15:0]"| SE["signext + sl2"]
    RF --> ALU["32-bit ALU<br/>(+Zero)"]
    SE --> MUX["mux2 #(32)"]
    MUX --> ALU
    ALU --> DMEM["dmem<br/>64×32 RAM"]
```

---

## Verification Summary (12/12 Testbenches PASS — 0 Warnings, 0 Errors)

| Exp | RTL Module(s) | Testbench | Verified Simulation Result |
| :---: | :--- | :--- | :--- |
| **E1** | `flopr.v`, `flopenr.v` | `tb_flopenr.v` | `flopr/flopenr: 0 errors -> PASS` |
| **E2** | `adder.v` | `tb_adder.v` | `adder: 1004 tests, 0 errors -> PASS` |
| **E3** | `pc_inc.v` | `tb_pc_inc.v` | `pc_inc: final pc = 00000060, 0 errors -> PASS` |
| **E4** | `imem.v` | `tb_imem.v` | `imem: 0 errors -> PASS` |
| **E5** | `fetch.v` | `tb_fetch.v` | 13 fetch cycles verified (`pc=0x00..0x28`) → **PASS** |
| **E6** | `mux2.v`, `signext.v`, `sl2.v` | `tb_mux2.v`, `tb_signext.v` | `mux2: 512 tests PASS`; `signext/sl2: 0 errors -> PASS` |
| **E7** | `regfile.v` | `tb_regfile.v` | `regfile: 0 errors -> PASS` (`$0` hardwired to 0) |
| **E8** | `alu.v` | `tb_alu.v` | `alu: 16 vectors, 0 errors -> PASS` |
| **E9** | `dmem.v` | `tb_dmem.v` | `dmem: 0 errors -> PASS` |
| **E10** | `rtype_dp.v` | `tb_rtype_dp.v` | `rtype_dp: 0 errors -> PASS` |
| **Board** | `lab4_e1_top` .. `lab4_e10_top` | `tb_boards.v` | `boards: 0 errors -> PASS` (all 10 DE2-115 wrappers) |

---

## Quartus Prime 20.1 Synthesis & Timing (`lab4_e3_top` on DE2-115)

| Metric | Measured Value (`EP4CE115F29C7`) |
| :--- | :--- |
| **Top-Level Entity** | `lab4_e3_top` (`PC = PC + 4` with `key_pulse` & 1 Hz `tick_gen`) |
| **Total Logic Elements** | `115 / 114,480 (< 1%)` (`112` combinational, `45` registers) |
| **Total I/O Pins** | `106 / 529 (20%)` |
| **Setup Slack (Slow 1200mV 85°C)** | **`+15.332 ns`** (`TNS = 0.000`) |
| **Hold Slack (Slow 1200mV 85°C)** | **`+0.410 ns`** (`TNS = 0.000`) |
| **Fmax (Slow 85°C / Slow 0°C)** | **`214.22 MHz` / `237.30 MHz`** |

---

## Real Hardware Demonstrations on Terasic DE2-115 (`EP4CE115F29C7`)

Verified directly on the physical Terasic DE2-115 FPGA board:

### Experiment 1 — 32-Bit PC Register (`lab4_e1_top`)
![Lab 4 Ex 1 DE2-115 Hardware](assets/kit_ex1_pc.jpg)
*DE2-115 Board Demo: `HEX7..HEX0 = 0002E763` loaded from `SW[17:0]` (switch inputs mirrored on `LEDR`).*

### Experiment 2 — 32-Bit Signed Adder (`lab4_e2_top`)
![Lab 4 Ex 2 DE2-115 Hardware](assets/kit_ex2_adder.jpg)
*DE2-115 Board Demo: `a = 0x24` (`HEX7-6`), `b = 0x39` (`HEX5-4`) → `y = a + b = 0x005D` (`HEX3-0 = 005D`).*

### Experiment 3 — `PC = PC + 4` Incrementer (`lab4_e3_top` / `lab4.sof`)
![Lab 4 Ex 3 DE2-115 Hardware](assets/kit_ex3_pc_inc.jpg)
*DE2-115 Board Demo: `HEX7-4 = PC = 026C`, `HEX3-0 = PCPlus4 = 0270`, running in auto-step mode (`SW[17] = 1`) with `LEDG[0]` toggling each step.*

### Experiments 4 & 5 — Instruction Memory & Fetch (`imem` / `fetch`)
![Lab 4 Ex 4-5 DE2-115 Hardware](assets/kit_ex4_imem_fetch.jpg)
*DE2-115 Board Demo: `HEX7..HEX0` displaying fetched 32-bit MIPS instruction `0x20090001` (`addi $t1, $0, 1`).*

### Experiment 10 — Register File + 32-Bit ALU R-Type Datapath (`lab4_e10_top`)
![Lab 4 Ex 10 DE2-115 Hardware](assets/kit_ex10_rtype_dp.jpg)
*DE2-115 Board Demo: `HEX7-4 = R[rd][15:0] = 035E`, `HEX3-0 = ALU result = 0000`, with `LEDG[0] = 1` (`Zero` flag).*

---

## Waveform Verification Evidence

![PC+4 Waveform](assets/wave_pc_inc.png)
*Figure 1: Experiment 3 (`pc_inc`) — synchronous increment by 4 and clock-enable hold behavior.*

![Fetch Waveform](assets/wave_fetch.png)
*Figure 2: Experiment 5 (`fetch`) — sequential instruction fetch from `imem`.*

![R-Type Datapath Waveform](assets/wave_rtype_dp.png)
*Figure 3: Experiment 10 (`rtype_dp`) — Register File + 32-bit ALU integrated execution.*

![Logic Gates Timing](assets/fig_gates.png)
*Figure 4: Combinational building block timing check (`fig_gates.png`).*

---

## How to Reproduce

```powershell
# Run all 12 self-checking testbenches
sh sim/run_all.sh

# Open in Quartus Prime 20.1 Lite
# File -> Open Project -> lab4.qpf
```
