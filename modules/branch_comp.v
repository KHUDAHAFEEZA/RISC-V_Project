// branch_comp.v
module branch_comp (
    input  [31:0] rs1,
    input  [31:0] rs2,
    output        branch_taken
);

    assign branch_taken = (rs1 == rs2) ? 1'b1 : 1'b0;

endmodule