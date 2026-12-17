module soc_top (
    input clk,
    input rst,
    output [31:0] alu_result,
    output [31:0] write_back_data
);

    wire [31:0] pc;
    wire [31:0] instruction;
    wire [31:0] dmem_read_data;
    wire [31:0] dmem_write_data;
    wire [31:0] dmem_addr;
    wire MemRead, MemWrite;
    wire branch_taken;
    wire        jump;
    wire [31:0] jump_target;

// datapath
datapath u_dp (
    .clk(clk),
    .rst(rst),
    .instruction(instr),
    .pc(pc),
    .alu_result(alu_result),
    .branch_taken(branch_taken),
    .jump(jump),                 // NEW
    .jump_target(jump_target)    // NEW
);

// IF stage
if_stage u_if (
    .clk(clk),
    .rst(rst),
    .branch_taken(branch_taken),
    .branch_offset(imm_branch),  // whatever you were feeding before for branches
    .jump(jump),                 // NEW
    .jump_target(jump_target),   // NEW
    .pc(pc),
    .instr(instr)
);

    // PC + Instruction Fetch
    pc_if if_stage (
        .clk(clk),
        .rst(rst),
        .branch_taken(branch_taken),
        .imm(32'd0),  // for now, no actual PC branch jump
        .pc(pc),
        .instr(instruction)
    );

    // Datapath
    datapath dp (
        .clk(clk),
        .rst(rst),
        .instruction(instruction),
        .pc(pc),
        .alu_result(alu_result),
        .branch_taken(branch_taken),
        .dmem_read_data(dmem_read_data),
        .dmem_write_data(dmem_write_data),
        .dmem_addr(dmem_addr),
        .MemRead(MemRead),
        .MemWrite(MemWrite),
        .write_back_data(write_back_data)
    );

    // Data Memory
    dmem data_memory (
        .clk(clk),
        .MemRead(MemRead),
        .MemWrite(MemWrite),
        .addr(dmem_addr),
        .write_data(dmem_write_data),
        .read_data(dmem_read_data)
    );

    // inside soc_top
    soc_monitor monitor_inst (
        .clk(clk),
        .rst(rst),
        .pc(pc_wire),
        .instr(instr_wire),
        .dmem_addr(dmem_addr),
        .dmem_wdata(dmem_wdata),
     .dmem_we(dmem_we),
    // tap register file outputs (add in regfile.v if not exposed)
    .reg_x1(datapath_inst.rf.regs[1]),
    .reg_x2(datapath_inst.rf.regs[2]),
    .reg_x3(datapath_inst.rf.regs[3]),
    .reg_x4(datapath_inst.rf.regs[4]),
    .reg_x5(datapath_inst.rf.regs[5]),
    .reg_x6(datapath_inst.rf.regs[6]),
    .reg_x7(datapath_inst.rf.regs[7])
);

endmodule