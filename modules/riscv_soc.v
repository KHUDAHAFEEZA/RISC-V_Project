module riscv_soc (
    input clk,
    input rst
);

    wire [31:0] instruction;
    wire [31:0] pc;
    wire [31:0] alu_result;
    wire branch_taken;

    // Program Counter
    reg [31:0] pc_reg;

    assign pc = pc_reg;

    always @(posedge clk or posedge rst) begin
        if (rst)
            pc_reg <= 0;
        else if (branch_taken)
            pc_reg <= pc_reg + 4; // In real case, use branch target
        else
            pc_reg <= pc_reg + 4;
    end

    // Instruction Memory (ROM-style)
    reg [31:0] imem [0:31];

    initial begin
        // Sample instructions
        imem[0] = 32'b0000000_00010_00001_000_00101_0110011; // ADD x5, x1, x2
        imem[1] = 32'b0100000_00100_00011_000_00110_0110011; // SUB x6, x3, x4
        imem[2] = 32'b0000000_00010_00001_000_00000_1100011; // BEQ x1, x2
    end

    assign instruction = imem[pc_reg[6:2]];

    // Connect the datapath
    datapath dp (
        .clk(clk),
        .rst(rst),
        .instruction(instruction),
        .pc(pc),
        .alu_result(alu_result),
        .branch_taken(branch_taken)
    );

endmodule