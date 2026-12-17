// tb_branch_comp.v
`timescale 1ns/1ps

module tb_branch_comp;

    reg [31:0] rs1, rs2;
    wire branch_taken;

    branch_comp uut (
        .rs1(rs1),
        .rs2(rs2),
        .branch_taken(branch_taken)
    );

    initial begin
        $display("Testing Branch Comparator:");

        rs1 = 32'hA5A5A5A5; rs2 = 32'hA5A5A5A5;
        #5 $display("rs1 == rs2: branch_taken = %b (Expect 1)", branch_taken);

        rs1 = 32'h12345678; rs2 = 32'h87654321;
        #5 $display("rs1 != rs2: branch_taken = %b (Expect 0)", branch_taken);

        $finish;
    end

endmodule