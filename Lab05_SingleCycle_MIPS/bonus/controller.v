`timescale 1ns/1ps
// controller (Lab 5 Bonus): adds andi, slti, lui, jal, jr
module controller (input  [5:0] op, funct,
                   input        zero,
                   output       memtoreg, memwrite,
                   output       pcsrc, alusrc,
                   output       regdst, regwrite,
                   output       jump, zeroext, lui, jal, jr,
                   output [2:0] alucontrol,
                   output       branch);
  wire [2:0] aluop;
  wire       bne, regwrite_raw;

  maindec md (.op(op), .memtoreg(memtoreg), .memwrite(memwrite), .branch(branch), .bne(bne),
              .alusrc(alusrc), .regdst(regdst), .regwrite(regwrite_raw), .jump(jump),
              .zeroext(zeroext), .lui(lui), .jal(jal), .aluop(aluop));
  aludec  ad (.funct(funct), .aluop(aluop), .alucontrol(alucontrol));

  assign jr       = (op == 6'b000000) && (funct == 6'b001000);
  assign regwrite = regwrite_raw & ~jr;
  assign pcsrc    = (branch & zero) | (bne & ~zero);
endmodule
