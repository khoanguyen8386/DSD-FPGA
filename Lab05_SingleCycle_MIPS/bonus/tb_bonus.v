`timescale 1ns/1ps
// Self-checking testbench for Lab 5 Bonus (andi, slti, lui, jal, jr, MMIO)
module tb_bonus;
  reg         clk = 0;
  reg  [3:0]  KEY = 4'b1111;
  reg  [17:0] SW  = 18'b0;
  wire [17:0] LEDR;
  wire [8:0]  LEDG;
  wire [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7;

  integer err = 0;

  always #10 clk = ~clk;

  lab8_bonus_top #(.N_SLOW(2), .N_FAST(1),
                   .PROG0("bonus_prog.dat"),
                   .PROG1("mmio_loop.dat")) dut (
    .CLOCK_50(clk), .KEY(KEY), .SW(SW),
    .LEDR(LEDR), .LEDG(LEDG),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

  task check(input [31:0] got, input [31:0] exp, input [127:0] label);
    begin
      if (got !== exp) begin
        $display("ERROR %0s: got %08h, expected %08h", label, got, exp);
        err = err + 1;
      end else begin
        $display("  ok  %0s = %08h", label, got);
      end
    end
  endtask

  initial begin
    $dumpfile("tb_bonus.vcd");
    $dumpvars(0, tb_bonus);

    // ---- TEST 1: PROG0 (andi, slti, lui+ori=0x12345678, jal/jr subroutine) ----
    $display("=== TEST 1: Bonus ISA (andi, slti, lui, ori, jal, jr) ===");
    SW = 18'b11_0000_0000_0000_0000;   // SW[17:16]=11 (fast run), SW[12]=0 (PROG0)
    KEY[1] = 0;
    repeat (4) @(posedge clk);
    KEY[1] = 1;
    repeat (30) @(posedge clk);
    #1;

    check(dut.cpu.dp.rf.rf[2],  32'hFFFFFFFF, "$2 (addi -1)");
    check(dut.cpu.dp.rf.rf[3],  32'h000000FF, "$3 (andi 00FF)");
    check(dut.cpu.dp.rf.rf[4],  32'h00008001, "$4 (andi 8001)");
    check(dut.cpu.dp.rf.rf[5],  32'h00000001, "$5 (slti -1<5)");
    check(dut.cpu.dp.rf.rf[6],  32'h00000000, "$6 (slti 255<-1)");
    check(dut.cpu.dp.rf.rf[8],  32'h12345678, "$8 (lui+ori)");
    check(dut.cpu.dp.rf.rf[17], 32'h00000014, "$17 (jal/jr 20)");
    check(dut.cpu.dp.rf.rf[31], 32'h00000024, "$ra (PC+4)");
    check(dut.dm.RAM[20],       32'h00000014, "Mem[80] (sub)");
    check(dut.dm.RAM[21],       32'h12345678, "Mem[84] (const)");
    check(dut.dm.RAM[22],       32'h00000024, "Mem[88] ($ra)");
    check({31'b0, LEDG[0]},     32'h00000001, "LEDG[0] (PASS)");

    // ---- TEST 2: PROG1 (Memory-Mapped I/O: lw 0xF8 -> sw 0xFC) ----
    $display("=== TEST 2: Memory-Mapped I/O (0xF8 SW -> 0xFC LEDR) ===");
    SW = 18'b11_0001_0101_1010_1100;   // SW[17:16]=11, SW[12]=1 (PROG1), pattern=0x315AC
    KEY[1] = 0;
    repeat (4) @(posedge clk);
    KEY[1] = 1;
    repeat (10) @(posedge clk);
    #1;
    check({14'b0, LEDR}, {14'b0, SW}, "MMIO pat1");

    SW = 18'b11_0001_1111_0000_0101;   // change switches live -> 0x31F05
    repeat (10) @(posedge clk);
    #1;
    check({14'b0, LEDR}, {14'b0, SW}, "MMIO pat2");

    $display("LAB 5 BONUS RESULT: %0d errors -> %s", err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
