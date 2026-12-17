// testbenches/tb_pc_if.v
`timescale 1ns / 1ps

module tb_pc_if;

    reg clk = 0;
    reg reset;
    wire [31:0] instruction;
    wire [31:0] pc;

    // Instantiate
    pc_if dut (
        .clk(clk),
        .reset(reset),
        .instruction(instruction),
        .pc(pc)
    );

    // Clock generation
    always #5 clk = ~clk;

    initial begin
        $display("Testing PC + IF Stage:");
        reset = 1; #10;
        reset = 0;

        repeat (5) begin
            @(posedge clk);
            $display("PC: %0d | Instruction: %h", pc, instruction);
        end

        $finish;
    end

endmodule