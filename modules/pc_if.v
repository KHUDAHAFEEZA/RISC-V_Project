// pc_if.v — PC update with priority: JUMP > BRANCH > +4

module if_stage (
    input         clk,
    input         rst,

    // existing branch path
    input         branch_taken,
    input  [31:0] branch_offset,   // usually B-imm

    // NEW jump path
    input         jump,
    input  [31:0] jump_target,

    output reg [31:0] pc,
    output      [31:0] instr
);

    wire [31:0] pc_plus4 = pc + 32'd4;
    reg  [31:0] pc_next;

    always @(*) begin
        if (jump)
            pc_next = jump_target;
        else if (branch_taken)
            pc_next = pc + branch_offset;
        else
            pc_next = pc_plus4;
    end

    always @(posedge clk or posedge rst) begin
        if (rst) pc <= 32'd0;
        else     pc <= pc_next;
    end

    // instruction memory
    imem imem_inst (
        .addr (pc),
        .instr(instr)
    );

endmodule