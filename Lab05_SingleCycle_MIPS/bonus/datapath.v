`timescale 1ns/1ps
// datapath (Lab 5 Bonus): supports andi, slti, lui, jal, jr
module datapath (input         clk, reset, en,
                 input         memtoreg, pcsrc,
                 input         alusrc, regdst,
                 input         regwrite, jump, zeroext, lui, jal, jr,
                 input  [2:0]  alucontrol,
                 output        zero,
                 output [31:0] pc,
                 input  [31:0] instr,
                 output [31:0] aluout, writedata,
                 input  [31:0] readdata,
                 input  [4:0]  dbg_ra,
                 output [31:0] dbg_rd);
  wire [4:0]  writereg_base, writereg;
  wire [31:0] pcnext_j, pcnext, pcnextbr, pcplus4, pcbranch;
  wire [31:0] signimm, signimmsh;
  wire [31:0] srca, srcb;
  wire [31:0] res_mem, res_lui, result;

  // Fetch
  flopenr #(32) pcreg  (.clk(clk), .reset(reset), .en(en), .d(pcnext), .q(pc));
  adder         pcadd1 (.a(pc), .b(32'd4), .y(pcplus4));

  // Register File + destination mux (rt / rd / $ra=31 for jal)
  mux2 #(5)   wrmux0  (.d0(instr[20:16]), .d1(instr[15:11]), .s(regdst), .y(writereg_base));
  mux2 #(5)   wrmux1  (.d0(writereg_base), .d1(5'd31), .s(jal), .y(writereg));

  regfile     rf      (.clk(clk), .we3(regwrite & en),
                       .ra1(instr[25:21]), .ra2(instr[20:16]), .wa3(writereg),
                       .wd3(result), .rd1(srca), .rd2(writedata),
                       .ra3(dbg_ra), .rd3(dbg_rd));

  // Immediate extension & ALU
  immext      se      (.a(instr[15:0]), .zeroext(zeroext), .y(signimm));
  mux2 #(32)  srcbmux (.d0(writedata), .d1(signimm), .s(alusrc), .y(srcb));
  alu         alu     (.a(srca), .b(srcb), .alucontrol(alucontrol), .result(aluout), .zero(zero));

  // Writeback mux chain: aluout/readdata -> lui ({imm,16'b0}) -> jal (pcplus4)
  mux2 #(32)  resmux0 (.d0(aluout),  .d1(readdata),             .s(memtoreg), .y(res_mem));
  mux2 #(32)  resmux1 (.d0(res_mem), .d1({instr[15:0], 16'b0}), .s(lui),      .y(res_lui));
  mux2 #(32)  resmux2 (.d0(res_lui), .d1(pcplus4),              .s(jal),      .y(result));

  // Next PC: branch -> jump/jal -> jr (srca)
  sl2         immsh   (.a(signimm), .y(signimmsh));
  adder       pcadd2  (.a(pcplus4), .b(signimmsh), .y(pcbranch));
  mux2 #(32)  pcbrmux (.d0(pcplus4), .d1(pcbranch), .s(pcsrc), .y(pcnextbr));
  mux2 #(32)  pcmux0  (.d0(pcnextbr), .d1({pcplus4[31:28], instr[25:0], 2'b00}),
                       .s(jump), .y(pcnext_j));
  mux2 #(32)  pcmux1  (.d0(pcnext_j), .d1(srca), .s(jr), .y(pcnext));
endmodule
