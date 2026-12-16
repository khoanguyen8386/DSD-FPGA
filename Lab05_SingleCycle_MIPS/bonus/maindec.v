`timescale 1ns/1ps
// maindec (Lab 5 Bonus): base + bne, ori + andi, slti, lui, jal
//   controls = {regwrite, regdst, alusrc, branch, bne, memwrite, memtoreg, jump, zeroext, lui, jal, aluop[2:0]}
//   aluop encoding:
//     3'b000 : ADD (lw, sw, addi)
//     3'b001 : SUB (beq, bne)
//     3'b010 : R-type (decode funct)
//     3'b011 : OR  (ori)
//     3'b100 : AND (andi)
//     3'b101 : SLT (slti)
module maindec (input  [5:0] op,
                output       memtoreg, memwrite, branch, bne, alusrc,
                output       regdst, regwrite, jump, zeroext, lui, jal,
                output [2:0] aluop);
  reg [13:0] controls;
  assign {regwrite, regdst, alusrc, branch, bne, memwrite,
          memtoreg, jump, zeroext, lui, jal, aluop} = controls;

  always @(*)
    case (op)
      6'b000000: controls = 14'b11000000000_010;  // R-type (jr masked in controller)
      6'b100011: controls = 14'b10100010000_000;  // lw
      6'b101011: controls = 14'b00100100000_000;  // sw
      6'b000100: controls = 14'b00010000000_001;  // beq
      6'b000101: controls = 14'b00001000000_001;  // bne
      6'b001000: controls = 14'b10100000000_000;  // addi
      6'b001010: controls = 14'b10100000000_101;  // slti (sign-ext, SLT)
      6'b001100: controls = 14'b10100000100_100;  // andi (zero-ext, AND)
      6'b001101: controls = 14'b10100000100_011;  // ori  (zero-ext, OR)
      6'b001111: controls = 14'b10100000010_000;  // lui  (imm << 16)
      6'b000010: controls = 14'b00000001000_000;  // j
      6'b000011: controls = 14'b10000001001_000;  // jal  ($ra <- PC+4, jump)
      default:   controls = 14'b00000000000_000;
    endcase
endmodule
