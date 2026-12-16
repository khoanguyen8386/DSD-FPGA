`timescale 1ns/1ps
// aludec (Lab 5 Bonus): supports ADD, SUB, R-type, OR (ori), AND (andi), SLT (slti)
module aludec (input      [5:0] funct,
               input      [2:0] aluop,
               output reg [2:0] alucontrol);
  always @(*)
    case (aluop)
      3'b000: alucontrol = 3'b010;            // ADD (lw, sw, addi)
      3'b001: alucontrol = 3'b110;            // SUB (beq, bne)
      3'b011: alucontrol = 3'b001;            // OR  (ori)
      3'b100: alucontrol = 3'b000;            // AND (andi)
      3'b101: alucontrol = 3'b111;            // SLT (slti)
      3'b010: case (funct)                    // R-type
        6'b100000: alucontrol = 3'b010;       // add
        6'b100010: alucontrol = 3'b110;       // sub
        6'b100100: alucontrol = 3'b000;       // and
        6'b100101: alucontrol = 3'b001;       // or
        6'b101010: alucontrol = 3'b111;       // slt
        default:   alucontrol = 3'b010;       // jr / nop safe default
      endcase
      default: alucontrol = 3'b010;
    endcase
endmodule
