// tb_alu.v
`timescale 1ns/1ps
module tb_alu;

    reg [31:0] operand1;
    reg [31:0] operand2;
    reg [3:0] alu_control;
    wire [31:0] result;
    wire zero;

    alu uut (
        .operand1(operand1),
        .operand2(operand2),
        .alu_control(alu_control),
        .result(result),
        .zero(zero)
    );

    initial begin
        $display("Testing ALU:");

        operand1 = 32'd10; operand2 = 32'd5;

        alu_control = 4'b0010; #10 $display("ADD: %d + %d = %d", operand1, operand2, result);
        alu_control = 4'b0110; #10 $display("SUB: %d - %d = %d", operand1, operand2, result);
        alu_control = 4'b0000; #10 $display("AND: %d & %d = %d", operand1, operand2, result);
        alu_control = 4'b0001; #10 $display("OR:  %d | %d = %d", operand1, operand2, result);
        alu_control = 4'b0111; #10 $display("SLT: %d < %d = %d", operand1, operand2, result);

        operand1 = 32'd5; operand2 = 32'd10;
        alu_control = 4'b0111; #10 $display("SLT: %d < %d = %d", operand1, operand2, result);

        operand1 = 32'd20; operand2 = 32'd20;
        alu_control = 4'b0110; #10 $display("SUB: %d - %d = %d | Zero = %b", operand1, operand2, result, zero);

        $finish;
    end

endmodule