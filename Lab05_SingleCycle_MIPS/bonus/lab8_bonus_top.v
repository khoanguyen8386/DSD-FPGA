`timescale 1ns/1ps
// ============================================================================
//  DSD Lab 5 Bonus Top Level for Terasic DE2-115 (Cyclone IV E EP4CE115F29C7)
//  - Extended ISA: andi, slti, lui, jal, jr (+ base + bne, ori)
//  - Memory-Mapped I/O (DDCA 9.2):
//      0x000000F8 (read)  -> SW[17:0] (zero-extended to 32 bits)
//      0x000000FC (write) -> LEDR[17:0] (latched output port, bypasses dmem)
//  - SW[12] = 0 -> PROG0 (bonus_prog.dat: tests andi/slti/lui+ori=0x12345678/jal+jr)
//  - SW[12] = 1 -> PROG1 (mmio_loop.dat: copies SW[17:0] to LEDR[17:0] in a loop)
// ============================================================================
module lab8_bonus_top #(parameter integer N_SLOW = 25_000_000,
                        parameter integer N_FAST = 5_000_000,
                        parameter         PROG0  = "bonus_prog.dat",
                        parameter         PROG1  = "mmio_loop.dat")
  (input         CLOCK_50,
   input  [3:0]  KEY,
   input  [17:0] SW,
   output [17:0] LEDR,
   output [8:0]  LEDG,
   output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);

  wire clk = CLOCK_50;

  // Synchronized reset from KEY[1]
  reg [1:0] rsync;
  always @(posedge clk or negedge KEY[1])
    if (!KEY[1]) rsync <= 2'b11;
    else         rsync <= {rsync[0], 1'b0};
  wire reset = rsync[1];

  // Clock enable: KEY[0] single-step, or SW[17]=1 free-run (SW[16]=0 slow, 1 fast)
  wire step, tick_slow, tick_fast, pressed0;
  key_pulse kp0 (.clk(clk), .rst_n(1'b1), .key_n(KEY[0]), .pulse(step), .pressed(pressed0));
  tick_gen #(.N(N_SLOW)) ts (.clk(clk), .rst_n(~reset), .tick(tick_slow));
  tick_gen #(.N(N_FAST)) tf (.clk(clk), .rst_n(~reset), .tick(tick_fast));
  wire en = ~reset & (SW[17] ? (SW[16] ? tick_fast : tick_slow) : step);

  // Processor, dual instruction ROMs, data RAM + MMIO decoder
  wire [31:0] pc, instr, instr0, instr1, dataadr, writedata, dmem_rd, readdata, regval, memval;
  wire        memwrite;
  wire [8:0]  ctrl;
  wire [2:0]  alucontrol;
  reg         prog;
  always @(posedge clk) if (reset) prog <= SW[12];

  wire is_mmio_led = (dataadr == 32'h000000FC);
  wire is_mmio_sw  = (dataadr == 32'h000000F8);
  reg  [17:0] mmio_ledr;

  always @(posedge clk)
    if (reset)
      mmio_ledr <= 18'b0;
    else if (memwrite & en & is_mmio_led)
      mmio_ledr <= writedata[17:0];

  assign readdata = is_mmio_sw ? {14'b0, SW} : dmem_rd;

  mips cpu (.clk(clk), .reset(reset), .en(en), .pc(pc), .instr(instr), .memwrite(memwrite),
            .aluout(dataadr), .writedata(writedata), .readdata(readdata),
            .dbg_ra(SW[4:0]), .dbg_rd(regval), .dbg_ctrl(ctrl), .dbg_alucontrol(alucontrol));

  imem #(.FILE(PROG0)) im0 (.a(pc[7:2]), .rd(instr0));
  imem #(.FILE(PROG1)) im1 (.a(pc[7:2]), .rd(instr1));
  assign instr = prog ? instr1 : instr0;

  dmem dm (.clk(clk), .we(memwrite & en & ~is_mmio_led), .a(dataadr), .wd(writedata),
           .rd(dmem_rd), .a2(SW[10:5]), .rd2(memval));

  // Cycle counter & PASS indicator (writes 0x12345678 to addr 0x54)
  reg [31:0] count;
  reg        pass, blink;
  always @(posedge clk)
    if (reset) begin count <= 0; pass <= 1'b0; blink <= 1'b0; end
    else if (en) begin
      count <= count + 1;
      blink <= ~blink;
      if (memwrite && dataadr == 32'h00000054 && writedata == 32'h12345678) pass <= 1'b1;
    end
  wire halted = (instr[31:26] == 6'b000010) && ({pc[31:28], instr[25:0], 2'b00} == pc);

  reg [31:0] show;
  always @(*)
    case (SW[15:13])
      3'd0: show = pc;
      3'd1: show = instr;
      3'd2: show = dataadr;
      3'd3: show = writedata;
      3'd4: show = regval;
      3'd5: show = memval;
      3'd6: show = count;
      default: show = readdata;
    endcase

  hex7seg h0 (.hex(show[3:0]),   .seg(HEX0));
  hex7seg h1 (.hex(show[7:4]),   .seg(HEX1));
  hex7seg h2 (.hex(show[11:8]),  .seg(HEX2));
  hex7seg h3 (.hex(show[15:12]), .seg(HEX3));
  hex7seg h4 (.hex(show[19:16]), .seg(HEX4));
  hex7seg h5 (.hex(show[23:20]), .seg(HEX5));
  hex7seg h6 (.hex(show[27:24]), .seg(HEX6));
  hex7seg h7 (.hex(show[31:28]), .seg(HEX7));

  // In MMIO mode (prog=1), LEDR shows the memory-mapped output register 0xFC
  assign LEDR = prog ? mmio_ledr : {SW[17], SW[4:0], alucontrol, ctrl};
  assign LEDG = {blink, halted, 4'b0000, ctrl[0], memwrite, pass};
endmodule
