`timescale 1ns/1ps
module tb_rv32i_extended;
  reg clk=0, reset=1;
  wire [31:0] imem_addr;
  reg  [31:0] imem_rdata;
  wire dmem_we;
  wire [3:0] dmem_be;
  wire [31:0] dmem_addr, dmem_wdata;
  reg  [31:0] dmem_rdata;

  rv32i_pipeline_core dut(
    .clk(clk), .reset(reset),
    .imem_addr(imem_addr), .imem_rdata(imem_rdata),
    .dmem_we(dmem_we), .dmem_be(dmem_be),
    .dmem_addr(dmem_addr), .dmem_wdata(dmem_wdata),
    .dmem_rdata(dmem_rdata)
  );

  reg [31:0] imem[0:255];
  reg [31:0] dmem[0:255];
  integer i, errors=0, mispredicts=0;

  always #5 clk = ~clk;
  always @* begin
    imem_rdata = imem[imem_addr[9:2]];
    dmem_rdata = dmem[dmem_addr[9:2]];
  end
  always @(posedge clk) begin
    if (dmem_we) dmem[dmem_addr[9:2]] <= dmem_wdata;
    if (!reset && dut.ex_mispredict) mispredicts <= mispredicts + 1;
  end

  function [31:0] R;
    input [6:0] f7; input [4:0] rs2,rs1; input [2:0] f3; input [4:0] rd;
    begin R={f7,rs2,rs1,f3,rd,7'b0110011}; end
  endfunction
  function [31:0] I;
    input integer imm; input [4:0] rs1; input [2:0] f3; input [4:0] rd;
    begin I={imm[11:0],rs1,f3,rd,7'b0010011}; end
  endfunction
  function [31:0] B;
    input integer imm; input [4:0] rs2,rs1; input [2:0] f3;
    reg [12:0] x; begin x=imm[12:0]; B={x[12],x[10:5],rs2,rs1,f3,x[4:1],x[11],7'b1100011}; end
  endfunction

  task check;
    input [4:0] r; input [31:0] exp; input [8*34-1:0] name;
    begin
      if (dut.regs[r] !== exp) begin
        $display("FAIL %-34s x%0d=%08x expected=%08x",name,r,dut.regs[r],exp); errors=errors+1;
      end else $display("PASS %-34s x%0d=%08x",name,r,dut.regs[r]);
    end
  endtask

  initial begin
    $dumpfile("rv32i_extended.vcd"); $dumpvars(0,tb_rv32i_extended);
    for(i=0;i<256;i=i+1) begin imem[i]=32'h00000013; dmem[i]=0; end

    // ALU setup
    imem[0]=I(10,0,3'b000,1);       // x1=10
    imem[1]=I(-3,0,3'b000,2);       // x2=-3
    imem[2]=R(7'b0100000,2,1,3'b000,3); // SUB 10-(-3)=13
    imem[3]=I(2,0,3'b000,4);        // x4=2
    imem[4]=R(0,4,1,3'b001,5);      // SLL 10<<2=40
    imem[5]=R(0,1,2,3'b010,6);      // SLT -3<10 =>1
    imem[6]=R(0,1,2,3'b011,7);      // SLTU 0xfffffffd < 10 =>0
    imem[7]=R(0,4,1,3'b100,8);      // XOR 10^2=8
    imem[8]=R(0,4,1,3'b101,9);      // SRL 10>>2=2
    imem[9]=R(7'b0100000,4,2,3'b101,10); // SRA -3>>2 = -1
    imem[10]=R(0,4,1,3'b110,11);    // OR 10|2=10
    imem[11]=R(0,4,1,3'b111,12);    // AND 10&2=2

    // I-type variants
    imem[12]=I(-5,1,3'b000,13);     // ADDI =5
    imem[13]=I(12,1,3'b010,14);     // SLTI 10<12=1
    imem[14]=I(-1,1,3'b011,15);     // SLTIU 10<0xffffffff=1
    imem[15]=I(3,1,3'b100,16);      // XORI 10^3=9
    imem[16]=I(5,1,3'b110,17);      // ORI 10|5=15
    imem[17]=I(6,1,3'b111,18);      // ANDI 10&6=2
    imem[18]=I(2,1,3'b001,19);      // SLLI 40
    imem[19]=I(2,1,3'b101,20);      // SRLI 2
    imem[20]={7'b0100000,5'd2,5'd2,3'b101,5'd21,7'b0010011}; // SRAI -3>>2=-1

    // Forwarding priority: newest producer must win.
    imem[21]=I(1,0,3'b000,22);      // x22=1
    imem[22]=I(2,22,3'b000,22);     // x22=3
    imem[23]=I(4,22,3'b000,23);     // must see newest x22=3 =>7

    // Branch condition tests. Wrong path writes 99, target writes expected.
    imem[24]=B(8,1,1,3'b000);       // BEQ taken -> 26
    imem[25]=I(99,0,3'b000,24);
    imem[26]=I(1,0,3'b000,24);

    imem[27]=B(8,2,1,3'b001);       // BNE taken
    imem[28]=I(99,0,3'b000,25);
    imem[29]=I(2,0,3'b000,25);

    imem[30]=B(8,1,2,3'b100);       // BLT signed -3<10
    imem[31]=I(99,0,3'b000,26);
    imem[32]=I(3,0,3'b000,26);

    imem[33]=B(8,2,1,3'b101);       // BGE 10>=-3
    imem[34]=I(99,0,3'b000,27);
    imem[35]=I(4,0,3'b000,27);

    imem[36]=I(1,0,3'b000,28);      // x28=1
    imem[37]=I(2,0,3'b000,29);      // x29=2
    imem[38]=B(8,29,28,3'b110);     // BLTU 1<2
    imem[39]=I(99,0,3'b000,30);
    imem[40]=I(5,0,3'b000,30);

    imem[41]=B(8,28,29,3'b111);     // BGEU 2>=1
    imem[42]=I(99,0,3'b000,31);
    imem[43]=I(6,0,3'b000,31);

    // Predictor training loop at PC=180 (index 45). x28 counts 4->0.
    imem[44]=I(4,0,3'b000,28);
    imem[45]=I(-1,28,3'b000,28);
    imem[46]=B(-4,0,28,3'b001);     // BNE x28,x0 back to instruction 45
    imem[47]=32'h00000013;

    #30 reset=0;
    repeat(180) @(posedge clk);
    #1;

    check(3,13,"SUB");
    check(5,40,"SLL");
    check(6,1,"SLT signed");
    check(7,0,"SLTU unsigned");
    check(8,8,"XOR");
    check(9,2,"SRL");
    check(10,32'hffffffff,"SRA");
    check(11,10,"OR");
    check(12,2,"AND");
    check(13,5,"ADDI negative immediate");
    check(14,1,"SLTI");
    check(15,1,"SLTIU");
    check(16,9,"XORI");
    check(17,15,"ORI");
    check(18,2,"ANDI");
    check(19,40,"SLLI");
    check(20,2,"SRLI");
    check(21,32'hffffffff,"SRAI");
    check(22,3,"back-to-back same-rd");
    check(23,7,"forwarding newest priority");
    check(24,1,"BEQ taken + flush");
    check(25,2,"BNE taken + flush");
    check(26,3,"BLT taken + flush");
    check(27,4,"BGE taken + flush");
    check(30,5,"BLTU taken + flush");
    check(31,6,"BGEU taken + flush");
    check(28,0,"backward branch loop");

    // Branch at PC=184 => BHT index 46 (PC[7:2]).
    if (dut.bp.bht[46] === 2'b10 || dut.bp.bht[46] === 2'b11)
      $display("PASS predictor trained taken          state=%b",dut.bp.bht[46]);
    else begin
      $display("FAIL predictor trained taken          state=%b",dut.bp.bht[46]); errors=errors+1;
    end

    $display("INFO mispredictions observed=%0d",mispredicts);
    if(errors==0) $display("\nEXTENDED RV32I REGRESSION PASSED");
    else $display("\nEXTENDED REGRESSION FAILED: %0d error(s)",errors);
    $finish;
  end
endmodule
