`timescale 1ns/1ps

module tb_datapath;

    reg clk;
    reg rst;
    reg [31:0] instruction;
    reg [31:0] pc;
    wire [31:0] alu_result;
    wire branch_taken;

    datapath uut (
        .clk(clk),
        .rst(rst),
        .instruction(instruction),
        .pc(pc),
        .alu_result(alu_result),
        .branch_taken(branch_taken)
    );

    // Clock generation
    always #5 clk = ~clk;

    initial begin
        $display("Testing Datapath:");
        clk = 0;
        rst = 1;
        pc = 0;
        instruction = 0;
        #10;

        rst = 0;

        // Case 1: ADD x5 = x1 + x2
        // R-type: funct7(7b)=0000000, rs2(5b)=00010, rs1=00001, funct3=000, rd=00101, opcode=0110011
        instruction = 32'b0000000_00010_00001_000_00101_0110011;
        #10;
        $display("ADD: ALU Result = %h", alu_result);

        // Case 2: SUB x6 = x3 - x4
        // funct7=0100000, rs2=00100, rs1=00011, funct3=000, rd=00110, opcode=0110011
        instruction = 32'b0100000_00100_00011_000_00110_0110011;
        pc = 4;
        #10;
        $display("SUB: ALU Result = %h", alu_result);

        // Case 3: BEQ x1 == x2 => branch_taken = 1
        // opcode=1100011 (BEQ), funct3=000, rs1=00001, rs2=00010, imm=0
        instruction = 32'b0000000_00010_00001_000_00000_1100011;
        pc = 8;
        #10;
        $display("BEQ: Branch Taken = %b", branch_taken);

        $finish;
    end

endmodule