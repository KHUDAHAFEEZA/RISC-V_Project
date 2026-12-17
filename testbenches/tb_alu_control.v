// tb_alu_control.v
`timescale 1ns/1ps
module tb_alu_control;

    reg [1:0] ALUOp;
    reg [2:0] funct3;
    reg [6:0] funct7;
    wire [3:0] ALUControl;

    alu_control uut (
        .ALUOp(ALUOp),
        .funct3(funct3),
        .funct7(funct7),
        .ALUControl(ALUControl)
    );

    initial begin
        $display("Testing ALU Control Unit:");

        // LW -> ADD
        ALUOp = 2'b00; funct3 = 3'b000; funct7 = 7'b0000000;
        #10 $display("LW: ALUControl = %b (Expect 0010)", ALUControl);

        // BEQ -> SUB
        ALUOp = 2'b01; funct3 = 3'b000; funct7 = 7'b0000000;
        #10 $display("BEQ: ALUControl = %b (Expect 0110)", ALUControl);

        // R-type ADD
        ALUOp = 2'b10; funct3 = 3'b000; funct7 = 7'b0000000;
        #10 $display("ADD: ALUControl = %b (Expect 0010)", ALUControl);

        // R-type SUB
        ALUOp = 2'b10; funct3 = 3'b000; funct7 = 7'b0100000;
        #10 $display("SUB: ALUControl = %b (Expect 0110)", ALUControl);

        // AND
        ALUOp = 2'b10; funct3 = 3'b111; funct7 = 7'b0000000;
        #10 $display("AND: ALUControl = %b (Expect 0000)", ALUControl);

        // OR
        ALUOp = 2'b10; funct3 = 3'b110; funct7 = 7'b0000000;
        #10 $display("OR:  ALUControl = %b (Expect 0001)", ALUControl);

        // SLT
        ALUOp = 2'b10; funct3 = 3'b010; funct7 = 7'b0000000;
        #10 $display("SLT: ALUControl = %b (Expect 0111)", ALUControl);

        $finish;
    end

endmodule