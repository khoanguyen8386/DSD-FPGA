#!/bin/sh
# usage: ./run.sh B5a      (compiles the design files of one exercise with its testbench, runs it, writes tb_<id>.vcd)
#        ./run.sh all      (runs every exercise)
# needs Icarus Verilog (iverilog, vvp); view the waveform with gtkwave tb_<id>.vcd
cd "$(dirname "$0")"
mkdir -p sim
run() {
  case $1 in
    A1) F="design/A1_gates3.v tb/tb_A1.v" ;;
    A2) F="design/A2_nand_universal.v tb/tb_A2.v" ;;
    A3) F="design/A3_nor_universal.v tb/tb_A3.v" ;;
    A4) F="design/A4_range_detect.v tb/tb_A4.v" ;;
    A5) F="design/A5_pos_nor.v tb/tb_A5.v" ;;
    A6) F="design/A6_majority.v tb/tb_A6.v" ;;
    A7) F="design/A7_parity.v tb/tb_A7.v" ;;
    A8) F="design/A8_tristate.v tb/tb_A8.v" ;;
    B1) F="design/B1_ha_nand.v tb/tb_B1.v" ;;
    B2) F="design/B2_fa_from_ha.v tb/tb_B2.v" ;;
    B3) F="design/B3_fa_nand9.v tb/tb_B3.v" ;;
    B4) F="design/B4_subtractors.v tb/tb_B4.v" ;;
    B5a) F="design/B2_fa_from_ha.v design/B5_rca.v tb/tb_B5a.v" ;;
    B5b) F="design/B2_fa_from_ha.v design/B5_rca.v tb/tb_B5b.v" ;;
    B6) F="design/B2_fa_from_ha.v design/B6_addsub4.v tb/tb_B6.v" ;;
    B7) F="design/B7_cla4.v tb/tb_B7.v" ;;
    B8) F="design/B8_comparator.v tb/tb_B8.v" ;;
    B9) F="design/B2_fa_from_ha.v design/B9_mult2x2.v tb/tb_B9.v" ;;
    B10) F="design/B2_fa_from_ha.v design/B5_rca.v design/B10_mult4x4.v tb/tb_B10.v" ;;
    B11) F="design/B2_fa_from_ha.v design/B5_rca.v design/B11_bcd_adder.v tb/tb_B11.v" ;;
    B12) F="design/B2_fa_from_ha.v design/B12_inc_neg.v tb/tb_B12.v" ;;
    C1) F="design/C1_mux2.v tb/tb_C1.v" ;;
    C2) F="design/C1_mux2.v design/C2_mux4.v tb/tb_C2.v" ;;
    C3a) F="design/C1_mux2.v design/C2_mux4.v design/C3_mux8_16.v tb/tb_C3a.v" ;;
    C3b) F="design/C1_mux2.v design/C2_mux4.v design/C3_mux8_16.v tb/tb_C3b.v" ;;
    C4) F="design/C1_mux2.v design/C2_mux4.v design/C4_mux_function.v tb/tb_C4.v" ;;
    C5) F="design/C5_demux4.v tb/tb_C5.v" ;;
    C6a) F="design/C6_decoders.v tb/tb_C6a.v" ;;
    C6b) F="design/C6_decoders.v tb/tb_C6b.v" ;;
    C6c) F="design/C6_decoders.v tb/tb_C6c.v" ;;
    C7) F="design/C6_decoders.v design/C7_fa_decoder.v tb/tb_C7.v" ;;
    C8a) F="design/C8_encoders.v tb/tb_C8a.v" ;;
    C8b) F="design/C8_encoders.v tb/tb_C8b.v" ;;
    C9) F="design/C9_seg7.v tb/tb_C9.v" ;;
    C10) F="design/C10_gray.v tb/tb_C10.v" ;;
    C11) F="design/C1_mux2.v design/C11_shifter.v tb/tb_C11.v" ;;
    C12) F="design/B2_fa_from_ha.v design/B6_addsub4.v design/C1_mux2.v design/C2_mux4.v design/C12_alu4.v tb/tb_C12.v" ;;
    D1) F="design/D1_sr_latch.v tb/tb_D1.v" ;;
    D2) F="design/D1_sr_latch.v design/D2_gated_latch.v tb/tb_D2.v" ;;
    D3) F="design/D1_sr_latch.v design/D2_gated_latch.v design/D3_dff_ms.v tb/tb_D3.v" ;;
    D4) F="design/D4_dff_6nand.v tb/tb_D4.v" ;;
    D5) F="design/D4_dff_6nand.v design/D5_jk_t_ff.v tb/tb_D5.v" ;;
    E1) F="design/C1_mux2.v design/D4_dff_6nand.v design/E1_reg4.v tb/tb_E1.v" ;;
    E2) F="design/D4_dff_6nand.v design/E2_shift_sipo.v tb/tb_E2.v" ;;
    E3) F="design/C1_mux2.v design/C2_mux4.v design/D4_dff_6nand.v design/E3_univ_shift.v tb/tb_E3.v" ;;
    E4) F="design/D4_dff_6nand.v design/E4_ripple_cnt.v tb/tb_E4.v" ;;
    E5) F="design/D4_dff_6nand.v design/D5_jk_t_ff.v design/E5_sync_cnt.v tb/tb_E5.v" ;;
    E6) F="design/D4_dff_6nand.v design/D5_jk_t_ff.v design/E6_down_cnt_jk.v tb/tb_E6.v" ;;
    E7) F="design/D4_dff_6nand.v design/D5_jk_t_ff.v design/E7_bcd_cnt.v tb/tb_E7.v" ;;
    E8) F="design/D4_dff_6nand.v design/E8_ring_johnson.v tb/tb_E8.v" ;;
    E9) F="design/D4_dff_6nand.v design/E9_seq_counter.v tb/tb_E9.v" ;;
    E10) F="design/D4_dff_6nand.v design/E10_gray_cnt.v tb/tb_E10.v" ;;
    E11) F="design/D4_dff_6nand.v design/E11_lfsr4.v tb/tb_E11.v" ;;
    F1) F="design/D4_dff_6nand.v design/F1_moore101.v tb/tb_F1.v" ;;
    F2) F="design/D4_dff_6nand.v design/F2_mealy101.v tb/tb_F2.v" ;;
    F3) F="design/B2_fa_from_ha.v design/D4_dff_6nand.v design/F3_serial_adder.v tb/tb_F3.v" ;;
    G1) [ -f design/G1_lab1_fixed.v ] || { echo "G1: first write design/G1_lab1_fixed.v (the corrected copy of G1_lab1_buggy.v)"; return 0; }; F="design/G1_lab1_fixed.v tb/tb_G1.v" ;;
    G2) F="design/B2_fa_from_ha.v design/B6_addsub4.v design/C1_mux2.v design/C2_mux4.v design/C12_alu4.v design/D4_dff_6nand.v design/E1_reg4.v design/G2_accumulator.v tb/tb_G2.v" ;;
    *) echo "unknown exercise $1"; exit 1 ;;
  esac
  iverilog -g2005 -o sim/$1.vvp $F && (cd sim && vvp -n $1.vvp)
}
if [ "$1" = "all" ]; then for e in A1 A2 A3 A4 A5 A6 A7 A8 B1 B2 B3 B4 B5a B5b B6 B7 B8 B9 B10 B11 B12 C1 C2 C3a C3b C4 C5 C6a C6b C6c C7 C8a C8b C9 C10 C11 C12 D1 D2 D3 D4 D5 E1 E2 E3 E4 E5 E6 E7 E8 E9 E10 E11 F1 F2 F3 G1 G2; do run $e; done; else run "$1"; fi
