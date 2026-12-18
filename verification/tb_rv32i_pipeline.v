`timescale 1ns/1ps
module tb_rv32i_pipeline;
  reg clk=0, reset=1;
  wire [31:0] imem_addr;
  reg  [31:0] imem_rdata;
  wire dmem_we;
  wire [3:0] dmem_be;
  wire [31:0] dmem_addr, dmem_wdata;
  reg  [31:0] dmem_rdata;

  reg [31:0] imem [0:255];
  reg [31:0] dmem [0:255];
  integer i, errors=0, stalls=0, mispredicts=0;

  rv32i_pipeline_core dut(
    .clk(clk), .reset(reset),
    .imem_addr(imem_addr), .imem_rdata(imem_rdata),
    .dmem_we(dmem_we), .dmem_be(dmem_be), .dmem_addr(dmem_addr),
    .dmem_wdata(dmem_wdata), .dmem_rdata(dmem_rdata)
  );

  always #5 clk = ~clk;
  always @* begin
    if (imem_addr[31:10] == 0) imem_rdata = imem[imem_addr[9:2]];
    else imem_rdata = 32'h00000013;
    if (dmem_addr[31:10] == 0) dmem_rdata = dmem[dmem_addr[9:2]];
    else dmem_rdata = 32'd0;
  end
  always @(posedge clk) begin
    if (!reset && dmem_we && dmem_addr[31:10] == 0) dmem[dmem_addr[9:2]] <= dmem_wdata;
    if (!reset && dut.load_use_hazard) stalls <= stalls + 1;
    if (!reset && dut.ex_mispredict) mispredicts <= mispredicts + 1;
  end

  function automatic [31:0] enc_i(input integer imm, input [4:0] rs1, input [2:0] f3, input [4:0] rd, input [6:0] opc);
    reg [11:0] x; begin x=imm[11:0]; enc_i={x,rs1,f3,rd,opc}; end
  endfunction
  function automatic [31:0] enc_r(input [6:0] f7,input [4:0] rs2,input [4:0] rs1,input [2:0] f3,input [4:0] rd,input [6:0] opc);
    begin enc_r={f7,rs2,rs1,f3,rd,opc}; end
  endfunction
  function automatic [31:0] enc_s(input integer imm,input [4:0] rs2,input [4:0] rs1,input [2:0] f3,input [6:0] opc);
    reg [11:0] x; begin x=imm[11:0]; enc_s={x[11:5],rs2,rs1,f3,x[4:0],opc}; end
  endfunction
  function automatic [31:0] enc_b(input integer imm,input [4:0] rs2,input [4:0] rs1,input [2:0] f3,input [6:0] opc);
    reg [12:0] x; begin x=imm[12:0]; enc_b={x[12],x[10:5],rs2,rs1,f3,x[4:1],x[11],opc}; end
  endfunction
  function automatic [31:0] enc_u(input [19:0] imm20,input [4:0] rd,input [6:0] opc);
    begin enc_u={imm20,rd,opc}; end
  endfunction
  function automatic [31:0] enc_j(input integer imm,input [4:0] rd,input [6:0] opc);
    reg [20:0] x; begin x=imm[20:0]; enc_j={x[20],x[10:1],x[11],x[19:12],rd,opc}; end
  endfunction

  task check_reg(input integer r,input [31:0] exp,input [255:0] name);
    begin
      if (dut.regs[r] !== exp) begin $display("FAIL %-28s x%0d=%h expected=%h",name,r,dut.regs[r],exp); errors=errors+1; end
      else $display("PASS %-28s x%0d=%h",name,r,dut.regs[r]);
    end
  endtask

  initial begin
    $dumpfile("rv32i_pipeline.vcd"); $dumpvars(0,tb_rv32i_pipeline);
    for(i=0;i<256;i=i+1) begin imem[i]=32'h00000013; dmem[i]=0; end

    imem[0]  = enc_i(5,  0,3'b000, 1,7'b0010011); // addi x1,x0,5
    imem[1]  = enc_i(7,  0,3'b000, 2,7'b0010011); // addi x2,x0,7
    imem[2]  = enc_r(0,2,1,3'b000,3,7'b0110011);  // add x3,x1,x2
    imem[3]  = enc_r(0,1,3,3'b000,4,7'b0110011);  // add x4,x3,x1 (forward)
    imem[4]  = enc_s(0,4,0,3'b010,7'b0100011);    // sw x4,0(x0)
    imem[5]  = enc_i(0,0,3'b010,5,7'b0000011);    // lw x5,0(x0)
    imem[6]  = enc_r(0,1,5,3'b000,6,7'b0110011);  // add x6,x5,x1 (load-use)
    imem[7]  = enc_b(8,1,1,3'b000,7'b1100011);    // beq x1,x1,+8
    imem[8]  = enc_i(99,0,3'b000,7,7'b0010011);   // wrong path
    imem[9]  = enc_i(25,0,3'b000,7,7'b0010011);   // target
    imem[10] = enc_i(4,0,3'b000,10,7'b0010011);   // loop count
    imem[11] = enc_i(-1,10,3'b000,10,7'b0010011); // decrement
    imem[12] = enc_b(-4,0,10,3'b001,7'b1100011);  // bne x10,x0,-4
    imem[13] = enc_j(8,11,7'b1101111);             // jal x11,+8
    imem[14] = enc_i(99,0,3'b000,12,7'b0010011);  // skipped
    imem[15] = enc_i(33,0,3'b000,12,7'b0010011);
    imem[16] = enc_i(76,0,3'b000,13,7'b0010011);
    imem[17] = enc_i(0,13,3'b000,14,7'b1100111);  // jalr x14,x13,0
    imem[18] = enc_i(99,0,3'b000,15,7'b0010011);  // flushed
    imem[19] = enc_i(44,0,3'b000,15,7'b0010011);
    imem[20] = enc_i(123,0,3'b000,0,7'b0010011);  // x0 must stay 0
    imem[21] = enc_u(20'h12345,16,7'b0110111);     // lui
    imem[22] = enc_u(20'h00001,17,7'b0010111);     // auipc PC=88 -> 0x1058
    imem[23] = enc_i(-1,0,3'b000,18,7'b0010011);
    imem[24] = enc_i(1,0,3'b000,19,7'b0010011);
    imem[25] = enc_b(8,19,18,3'b100,7'b1100011);  // blt -1,1,+8
    imem[26] = enc_i(99,0,3'b000,20,7'b0010011);  // wrong path
    imem[27] = enc_i(55,0,3'b000,20,7'b0010011);
    imem[28] = enc_j(0,0,7'b1101111);              // stop loop

    repeat(3) @(posedge clk); reset <= 0;
    repeat(100) @(posedge clk);
    #1;

    check_reg(1,  32'd5,        "ADDI");
    check_reg(2,  32'd7,        "ADDI second operand");
    check_reg(3,  32'd12,       "ADD dependency");
    check_reg(4,  32'd17,       "EX/MEM forwarding");
    check_reg(5,  32'd17,       "LW after SW");
    check_reg(6,  32'd22,       "load-use recovery");
    check_reg(7,  32'd25,       "taken branch flush");
    check_reg(10, 32'd0,        "dynamic branch loop");
    check_reg(11, 32'd56,       "JAL link PC+4");
    check_reg(12, 32'd33,       "JAL target");
    check_reg(14, 32'd72,       "JALR link PC+4");
    check_reg(15, 32'd44,       "JALR flush/target");
    check_reg(0,  32'd0,        "x0 protection");
    check_reg(16, 32'h12345000, "LUI");
    check_reg(17, 32'h00001058, "AUIPC");
    check_reg(20, 32'd55,       "signed BLT + flush");
    if (dmem[0] !== 32'd17) begin $display("FAIL store memory dmem[0]=%h expected=00000011",dmem[0]); errors=errors+1; end
    else $display("PASS store memory                dmem[0]=%h",dmem[0]);
    if (stalls < 1) begin $display("FAIL load-use stall count=%0d expected >=1",stalls); errors=errors+1; end
    else $display("PASS load-use stall observed      count=%0d",stalls);
    if (dut.bp.bht[12] !== 2'b10) begin $display("FAIL predictor final state=%b expected=10 (weakly taken)",dut.bp.bht[12]); errors=errors+1; end
    else $display("PASS predictor learned loop       state=%b",dut.bp.bht[12]);
    $display("INFO mispredictions observed=%0d",mispredicts);

    if(errors==0) $display("\nALL TESTS PASSED");
    else $display("\nTESTS FAILED: %0d error(s)",errors);
    $finish;
  end
endmodule
