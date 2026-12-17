module datapath (
    input         clk,
    input         reset,
    input         reg_write,
    input         alu_src,
    input         mem_to_reg,
    input         mem_read,
    input         mem_write,
    input         branch,
    input  [1:0]  alu_op,
    output [6:0]  opcode,
    output [31:0] pc,
    output [31:0] alu_result_out,
    output [31:0] write_data_out,
    output [31:0] read_data_out
);

    reg [31:0] pc_reg;
    wire [31:0] instruction;
    wire [31:0] imm_gen_out;
    wire [31:0] read_data1, read_data2;
    wire [31:0] alu_input_b;
    wire [3:0]  alu_ctrl;
    wire [31:0] alu_result;
    wire        zero;
    wire [31:0] dmem_read_data;
    wire [31:0] wb_data;
    wire [31:0] pc_next;

    // Program Counter
    always @(posedge clk or posedge reset) begin
        if (reset)
            pc_reg <= 0;
        else
            pc_reg <= pc_next;
    end

    assign pc = pc_reg;

    // Instruction Memory
    imem IMEM (
        .addr(pc_reg[9:2]),
        .instruction(instruction)
    );

    assign opcode = instruction[6:0];

    // Register File
    reg_file RF (
        .clk(clk),
        .we(reg_write),
        .rs1(instruction[19:15]),
        .rs2(instruction[24:20]),
        .rd(instruction[11:7]),
        .wd(wb_data),
        .rd1(read_data1),
        .rd2(read_data2)
    );

    // Immediate Generator
    imm_gen IMMGEN (
        .instruction(instruction),
        .imm_out(imm_gen_out)
    );

    // ALU Control
    alu_control ALUCTRL (
        .funct7(instruction[30]),
        .funct3(instruction[14:12]),
        .alu_op(alu_op),
        .alu_ctrl(alu_ctrl)
    );

    // ALU input mux
    assign alu_input_b = alu_src ? imm_gen_out : read_data2;

    // ALU
    alu ALU (
        .a(read_data1),
        .b(alu_input_b),
        .alu_ctrl(alu_ctrl),
        .alu_result(alu_result),
        .zero(zero)
    );

    // Data Memory
    dmem DMEM (
        .clk(clk),
        .mem_write(mem_write),
        .mem_read(mem_read),
        .addr(alu_result),
        .write_data(read_data2),
        .read_data(dmem_read_data)
    );

    // Write-back mux
    assign wb_data = mem_to_reg ? dmem_read_data : alu_result;

    // Branch Target Calculation
    assign pc_next = (branch && zero) ? (pc_reg + imm_gen_out) : (pc_reg + 4);

    // Expose signals for monitoring
    assign alu_result_out  = alu_result;
    assign write_data_out  = read_data2;
    assign read_data_out   = dmem_read_data;

endmodule