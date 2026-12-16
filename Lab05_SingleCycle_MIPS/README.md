# Lab 05 — 32-Bit Single-Cycle MIPS Processor (+ ISA Extensions & MMIO)

> [← Back to Main Portfolio](../README.md)

**Target Hardware:** Terasic DE2-115 (`Intel Cyclone IV E EP4CE115F29C7`, 50 MHz)  
**Tools:** Intel Quartus Prime 20.1 Lite, Icarus Verilog (`iverilog` / `vvp`), Python Golden Assembler (`prog/mipsasm.py`)

---

## Architecture & Feature Tiers

This lab integrates a complete 32-bit **Harvard Single-Cycle MIPS processor** across three progressively richer hardware configurations:

1. **Base Processor (`rtl/`):** `add`, `sub`, `and`, `or`, `slt`, `addi`, `lw`, `sw`, `beq`, `j` + DE2-115 debug wrapper (`board/lab8_top.v`).
2. **Experiment 6 Extension (`exp6/`):** Adds **`bne`** (`PCSrc = (Branch & Zero) | (Bne & ~Zero)`) and **`ori`** (zero-extended immediate via `immext.v`, `ALUOp = 2'b11 -> OR`).
3. **Full Bonus Processor (`bonus/` + `quartus_bonus/`):** Adds **all 5 bonus extensions**:
   * **`andi`** (`op = 6'b001100`, ZeroExt + AND) and **`slti`** (`op = 6'b001010`, SignExt + SLT)
   * **`lui`** (`op = 6'b001111`, `R[rt] = {imm, 16'b0}`) — demonstrated loading `0x12345678` via `lui + ori`
   * **`jal`** (`R[31] = PC + 4; jump`) and **`jr`** (`PC = R[rs]`, masks `RegWrite`) — verified with a subroutine call/return
   * **Memory-Mapped I/O (`lab8_bonus_top.v`):** `lw` from `0x000000F8` reads `{14'b0, SW[17:0]}`; `sw` to `0x000000FC` drives `LEDR[17:0]` directly while suppressing `dmem` write.

---

## Verification Results (25/25 Simulation Logs PASS)

| Suite | Test Program / Testbench | Scope | Verified Result |
| :--- | :--- | :--- | :--- |
| **Unit Tests** | `tb_adder`, `tb_alu`, `tb_mux2`, `tb_regfile`, `tb_mem`, `tb_maindec`, `tb_aludec`, `tb_controller` | All datapath & control units | **0 errors → PASS** |
| **Stepwise CPU** | `prog_b_alu` (11 inst), `prog_c_mem` (11 inst), `prog_d_branch` (46 inst) | R-type/addi → lw/sw → beq/j | **0 errors → PASS** |
| **Full Base CPU** | `memfile` (16 inst), **`fib` (119 inst)**, `tb_lab8_top` | Full processor + Fibonacci loop | `Mem[84]=7`; `$8=0x03DB (987)`, `$9=0x063D (1597)` → **PASS** |
| **Exp 6 Negative** | `tb_top_base_lab6` | Base CPU running `lab6_prog1` | Fails at cycle 7 (`pc=0x1C`) — proves extension needed |
| **Exp 6 Extended** | `tb_controller_x`, `memfile`, `test_ext` (22 inst), `lab6_prog1`, `lab6_prog2` | `bne` + `ori` + regression | `$8=0x00008001` (zero-ext), `$11=0x0F`, **0 errors → PASS** |
| **Section III Bonus** | `bonus/tb_bonus.v` (`bonus_prog.dat` + `mmio_loop.dat`) | `andi`, `slti`, `lui+ori`, `jal/jr`, MMIO `0xF8`/`0xFC` | `$8=0x12345678`, `$17=20`, `$ra=0x24`, `LEDR==SW` → **0 errors PASS** |

---

## Quartus Prime 20.1 Synthesis & Critical Path Analysis (DE2-115)

| Quartus Prime 20.1 Metric (`EP4CE115F29C7`) | Base Processor (`quartus/lab8.qpf`) | Full Bonus Processor (`quartus_bonus/lab5_bonus.qpf`) |
| :--- | :---: | :---: |
| **Top-Level Entity** | `lab8_top` | `lab8_bonus_top` |
| **Total Logic Elements** | `5,602 / 114,480 (5%)` | `6,366 / 114,480 (6%)` |
| **Combinational Functions** | `4,936 (4%)` | `5,770 (5%)` |
| **Dedicated Logic Registers** | `3,187 (3%)` | `3,210 (3%)` |
| **I/O Pins** | `106 / 529 (20%)` | `106 / 529 (20%)` |
| **Setup Slack (Slow 1200mV 85°C @ 50 MHz)** | **`+0.111 ns`** (`TNS = 0.000`) | **`+0.395 ns`** (`TNS = 0.000`) |
| **Hold Slack (Slow 1200mV 85°C)** | **`+0.401 ns`** (`TNS = 0.000`) | **`+0.404 ns`** (`TNS = 0.000`) |
| **Fmax (Slow 1200mV 85°C)** | **`50.28 MHz`** (**PASS ≥ 50 MHz**) | **`51.01 MHz`** (**PASS ≥ 50 MHz**) |

### Static Timing Critical Path & `fib.asm` Performance (Bonus #4)
* **Measured Critical Path (from TimeQuest STA):** `mips:cpu|datapath:dp|flopenr:pcreg|q[6]` → `mips:cpu|datapath:dp|regfile:rf|rf[11][4]` with **Data Delay = `19.792 ns`** and **Clock Skew = `-0.095 ns`** — matching the textbook **DDCA Example 7.4 `lw` path** (`PC → imem → regfile → ALU → dmem → resmux → regfile`).
* **Execution Time of `fib.asm` (119 instructions):** `119 × 19.889 ns = 2.367 µs` at Fmax (`2.380 µs` at 50 MHz).
* **Primary Optimization Lever:** Replace distributed flip-flop `dmem`/`imem` arrays with Cyclone IV **M9K embedded block RAMs** or move to a **multi-cycle / pipelined** microarchitecture (see Lab 06 – Lab 08).

---

## How to Reproduce

```powershell
# 1. Run Bonus ISA + MMIO Verification (Icarus Verilog)
cd bonus
iverilog -g2005 -Wall -o tb_bonus.vvp tb_bonus.v lab8_bonus_top.v mips.v controller.v maindec.v aludec.v datapath.v ../exp6/immext.v ../rtl/adder.v ../rtl/alu.v ../rtl/dmem.v ../rtl/flopenr.v ../rtl/imem.v ../rtl/mux2.v ../rtl/regfile.v ../rtl/sl2.v ../board/lab8_board.v
vvp tb_bonus.vvp

# 2. Open Quartus Prime 20.1 Projects
#   Base  : quartus/lab8.qpf
#   Bonus : quartus_bonus/lab5_bonus.qpf
```
