# Lab 02 — Arithmetic, Display, Sequential Blocks & Mixed Verilog/VHDL

> [← Back to Main Portfolio](../README.md)

**Target Hardware:** Terasic DE2-115 (`Intel Cyclone IV E EP4CE115F29C7`, 50 MHz)  
**Languages:** Verilog-2005 + **VHDL-2008** (Mixed-Language Synthesis)  
**Tools:** Intel Quartus Prime 20.1 Lite, ModelSim-Intel FPGA 2020.1, GTKWave

---

## Architecture & Experiments Overview

This lab establishes clean synchronous FPGA design practices — **single global clock (`CLOCK_50`) with synchronous clock-enable pulses (`tick_gen`)**, full status-flag arithmetic, latch vs. flip-flop semantics, and mixed Verilog/VHDL synthesis:

| Exp | Top-Level / Modules | Description | ModelSim Verification |
| :---: | :--- | :--- | :--- |
| **Ex 1** | `lab2_ex1` (`hex7seg`) | 4-digit hex display for `SW[15:0]` + Student ID (`4039`) + `SW[17]` blanking | `16/16` patterns, `0 errors` → **PASS** |
| **Ex 2** | `lab2_ex2` (`alu4`) | 4-bit ALU (ADD, SUB, AND, OR, XOR, NOT, SHL, SHR) with flags `{N, V, C, Z}` | **2,048 / 2,048** exhaustive vectors → **PASS** |
| **Ex 3** | `lab2_ex3` (`d_latch`, `dff_async`, `dff_sync`, `reg_en`) | Contrasts transparent latch, async vs. sync reset flip-flops, and 8-bit load-enable register | All latch/FF/reset/enable checks → **PASS** |
| **Ex 4** | `lab2_ex4` (`tick_gen`, `bcd_counter`) | Single-clock `MM:SS` stopwatch (`1 Hz` + `100 Hz` fast test mode) + ID `4039` | 75 s → `01:15`, stop holds, sync clear → **PASS** |
| **Ex 5** | `lab2_ex5` (`knight_rider`, `lfsr8`) | 18-LED bidirectional Knight Rider + maximal-length 8-bit Fibonacci LFSR ($x^8+x^6+x^5+x^4+1$) | LFSR period = **255**, 1-LED bounce → **PASS** |
| **Ex 6** | `lab2_ex6` (`bcd_counter_vhd.vhd`) | **Mixed-Language Design:** Verilog top-level instantiating 4 cascaded **VHDL-2008** BCD counters | VHDL `tb_bcd_vhd` (37→37, 60→00) → **PASS** |

---

## Quartus Prime 20.1 Synthesis & Static Timing Analysis (DE2-115)

All 6 revisions in [`quartus/lab2.qpf`](quartus/lab2.qpf) compiled cleanly for `EP4CE115F29C7` with `rtl/lab2.sdc` (50 MHz constraint):

| Revision | Logic Elements | Dedicated Registers | I/O Pins | Fmax (Slow 1200mV 85°C) | Setup Slack |
| :--- | :---: | :---: | :---: | :---: | :---: |
| `lab2_ex1` (Hex 7-Seg) | `56` (< 1%) | `0` | `106` | Combinational | N/A |
| `lab2_ex2` (4-Bit ALU) | `64` (< 1%) | `0` | `106` | Combinational | N/A |
| `lab2_ex3` (Latch/FF/Reg) | `17` (< 1%) | `10` | `106` | Manual `KEY[0]` clk | N/A |
| `lab2_ex4` (MM:SS Verilog) | `141` (< 1%) | `62` | `106` | **191.06 MHz** | **+14.766 ns** |
| `lab2_ex5` (Knight Rider + LFSR) | `219` (< 1%) | `108` | `106` | **170.74 MHz** | **+14.143 ns** |
| `lab2_ex6` (MM:SS Mixed VHDL) | `141` (< 1%) | `61` | `106` | **168.10 MHz** | **+14.051 ns** |

> **Key Hardware Finding:** Quartus synthesizes the Verilog (`lab2_ex4`) and mixed Verilog/VHDL (`lab2_ex6`) stopwatches to the exact same **141 LEs** (differing by 1 register for `blink`), confirming zero synthesis overhead from mixed-HDL hierarchy.

---

## Real Hardware Demonstrations on Terasic DE2-115 (`EP4CE115F29C7`)

All 6 compiled bitstreams (`lab2_ex1.sof` – `lab2_ex6.sof`) were programmed and verified directly on the physical Terasic DE2-115 FPGA board:

### Experiment 1 — 7-Segment Hex Decoder & Student ID (`lab2_ex1`)
![Lab 2 Ex 1 DE2-115 Hardware](assets/kit_ex1_hex7seg.jpg)
*DE2-115 Board Demo: `HEX7..HEX4 = 4039` (`STUDENT_ID = 16'h4039`) and `HEX3..HEX0 = 4039` driven by `SW[15:0] = 0x4039` (switch bits mirrored on `LEDR`).*

### Experiment 2 — 4-Bit ALU with Status Flags `{N, V, C, Z}` (`lab2_ex2`)
![Lab 2 Ex 2 DE2-115 Hardware](assets/kit_ex2_alu4.jpg)
*DE2-115 Board Demo: `A = 0x3` (`HEX6`), `B = 0x6` (`HEX4`), `op = 5` (`NOT A`, `HEX2`) → `Y = 0xC` (`~4'b0011 = 4'b1100`, `HEX0`), with Negative flag `LEDG[3] = 1` (`{N, V, C, Z} = 4'b1000`).*

### Experiment 3 — Latch vs. Async/Sync Reset Flip-Flops & Load-Enable Register (`lab2_ex3`)
![Lab 2 Ex 3 DE2-115 Hardware GIF](assets/kit_ex3_storage.gif)
*Live DE2-115 Demo: Pressing `KEY[1]` (reset) immediately clears `dff_async` (`LEDR[1]`) while `dff_sync` (`LEDR[2]`) holds until the next manual clock press on `KEY[0]`; `d_latch` (`LEDR[0]`) tracks `SW[0]` transparently while `SW[1] = 1`.*

### Experiment 4 — Single-Clock `MM:SS` Stopwatch in Verilog (`lab2_ex4`)
![Lab 2 Ex 4 DE2-115 Hardware GIF](assets/kit_ex4_stopwatch_verilog.gif)
*Live DE2-115 Demo: Synchronous `CLOCK_50` + `tick_gen` stopwatch (`HEX3..HEX0` counting `MM:SS`, `HEX7..HEX4 = 4039`, `LEDR[0] = run`, `LEDG[0]` second-tick blink, `SW[17]` ×100 fast verification mode).*

### Experiment 5 — 18-LED Knight Rider & 8-Bit Fibonacci LFSR (`lab2_ex5`)
![Lab 2 Ex 5 DE2-115 Hardware GIF](assets/kit_ex5_knight_rider_lfsr.gif)
*Live DE2-115 Demo: Bidirectional single-LED Knight Rider sweeping `LEDR[17:0]` (speed selected via `SW[1:0]`) alongside the 255-state 8-bit LFSR (`HEX1..HEX0`) loaded from seed `0x39` (`HEX5..HEX4`).*

### Experiment 6 — Mixed Verilog + VHDL-2008 `MM:SS` Stopwatch (`lab2_ex6`)
![Lab 2 Ex 6 DE2-115 Hardware GIF](assets/kit_ex6_stopwatch_vhdl.gif)
*Live DE2-115 Demo: Verilog top-level instantiating four cascaded **VHDL-2008** `bcd_counter_vhd` entities running identically on hardware (`141 LEs`, `HEX7..HEX4 = 4039`, `SW[17]` ×100 fast mode).*

---

## Verification & Synthesis Screenshots

### Simulation Waveforms (GTKWave)
![Ex 2 ALU4 Waveform](assets/fig1_ex2_alu4_wave.png)
*Figure 1: Experiment 2 (`alu4`) exhaustive simulation across operations and `{N, V, C, Z}` status flags.*

![Ex 3 Storage Waveform](assets/fig2_ex3_storage_wave.png)
*Figure 2: Experiment 3 comparing transparent D-latch (`ql`), immediate async reset (`qa`) vs. clock-synchronous reset (`qs`), and 8-bit load-enable register (`qr = 0xA5`).*

![Ex 5 Knight Rider & LFSR](assets/fig3_ex5_kr_lfsr_wave.png)
*Figure 3: Experiment 5 verifying 18-bit Knight Rider single-LED bounce (`LR5[17:0]`) and 255-state LFSR (`lq[7:0]`).*

### Quartus Prime Flow Summary, RTL Viewer & Pin Planner
![Quartus Flow Summary](assets/fig4_ex4_quartus_summary.png)
*Figure 4: Quartus Prime 20.1 Flow Summary for `lab2_ex4` (`141 LEs`, `62 registers`, `106 pins`, 0 errors).*

![Ex 2 RTL Viewer](assets/fig5_ex2_rtl_viewer.png)
*Figure 5: RTL Viewer for `lab2_ex2` (`alu4` driving four `hex7seg` decoders and `{N, V, C, Z}` on `LEDG[3:0]`).*

![Ex 6 Mixed Verilog + VHDL RTL Viewer](assets/fig6_ex6_rtl_viewer_vhdl.png)
*Figure 6: RTL Viewer for `lab2_ex6` showing Verilog `tick_gen` driving four cascaded VHDL `bcd_counter_vhd` instances and Student ID `4039`.*

![Pin Planner DE2-115](assets/fig7_pin_planner_de2_115.png)
*Figure 7: Cyclone IV E `EP4CE115F29C7` Pin Planner with DE2-115 assignments (`CLOCK_50 = PIN_Y2`, `HEX0..7`, `SW`, `KEY`, `LEDR`, `LEDG`).*

---

## How to Reproduce

```powershell
# 1. ModelSim Verification (Verilog Ex1-5 + VHDL-2008 Ex6)
cd rtl
vlib work
vlog -sv lab2_ex1.v lab2_ex2.v lab2_ex3.v lab2_ex4.v lab2_ex5.v tb_lab2.v
vsim -c -do "run -all; quit -f" work.tb_lab2
vcom -2008 bcd_counter_vhd.vhd tb_bcd_vhd.vhd
vsim -c -do "run -all; quit -f" work.tb

# 2. Quartus Prime 20.1 Synthesis
# Open quartus/lab2.qpf -> select revision lab2_ex1 .. lab2_ex6 -> Start Compilation
```
