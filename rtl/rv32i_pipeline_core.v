module rv32i_pipeline_core(
    input clk,
    input reset,
    output [31:0] imem_addr,
    input  [31:0] imem_rdata,
    output        dmem_we,
    output [3:0]  dmem_be,
    output [31:0] dmem_addr,
    output [31:0] dmem_wdata,
    input  [31:0] dmem_rdata
);
    localparam ALU_ADD=4'd0, ALU_SUB=4'd1, ALU_SLL=4'd2, ALU_SLT=4'd3,
               ALU_SLTU=4'd4, ALU_XOR=4'd5, ALU_SRL=4'd6, ALU_SRA=4'd7,
               ALU_OR=4'd8, ALU_AND=4'd9, ALU_COPY_B=4'd10;

    reg [31:0] regs[0:31];
    integer i;

    reg [31:0] pc;
    assign imem_addr = pc;

    wire [6:0] if_opcode = imem_rdata[6:0];
    wire if_is_branch = (if_opcode == 7'b1100011);
    wire if_is_jal = (if_opcode == 7'b1101111);
    wire [31:0] if_bimm = {{19{imem_rdata[31]}},imem_rdata[31],imem_rdata[7],imem_rdata[30:25],imem_rdata[11:8],1'b0};
    wire [31:0] if_jimm = {{11{imem_rdata[31]}},imem_rdata[31],imem_rdata[19:12],imem_rdata[20],imem_rdata[30:21],1'b0};
    wire bp_taken;
    wire if_pred_taken = if_is_jal | (if_is_branch & bp_taken);
    wire [31:0] if_pred_target = if_is_jal ? (pc + if_jimm) : (pc + if_bimm);
    wire [31:0] predicted_next_pc = if_pred_taken ? if_pred_target : (pc + 32'd4);

    reg ifid_valid;
    reg [31:0] ifid_pc, ifid_instr, ifid_pred_target;
    reg ifid_pred_taken;

    wire [6:0] id_opcode = ifid_instr[6:0];
    wire [2:0] id_funct3 = ifid_instr[14:12];
    wire [6:0] id_funct7 = ifid_instr[31:25];
    wire [4:0] id_rs1 = ifid_instr[19:15];
    wire [4:0] id_rs2 = ifid_instr[24:20];
    wire [4:0] id_rd  = ifid_instr[11:7];

    reg id_regwrite, id_memread, id_memwrite, id_memtoreg, id_alusrc;
    reg id_branch, id_jal, id_jalr, id_lui, id_auipc;
    reg [3:0] id_aluop;
    reg [31:0] id_imm;
    always @(*) begin
        id_regwrite=0; id_memread=0; id_memwrite=0; id_memtoreg=0; id_alusrc=0;
        id_branch=0; id_jal=0; id_jalr=0; id_lui=0; id_auipc=0; id_aluop=ALU_ADD; id_imm=0;
        case (id_opcode)
          7'b0110011: begin
            id_regwrite=1;
            case(id_funct3)
              3'b000: id_aluop = id_funct7[5] ? ALU_SUB : ALU_ADD;
              3'b001: id_aluop = ALU_SLL; 3'b010: id_aluop=ALU_SLT; 3'b011:id_aluop=ALU_SLTU;
              3'b100: id_aluop = ALU_XOR; 3'b101: id_aluop=id_funct7[5]?ALU_SRA:ALU_SRL;
              3'b110: id_aluop = ALU_OR; 3'b111: id_aluop=ALU_AND;
            endcase
          end
          7'b0010011: begin
            id_regwrite=1; id_alusrc=1; id_imm={{20{ifid_instr[31]}},ifid_instr[31:20]};
            case(id_funct3)
              3'b000:id_aluop=ALU_ADD; 3'b010:id_aluop=ALU_SLT; 3'b011:id_aluop=ALU_SLTU;
              3'b100:id_aluop=ALU_XOR; 3'b110:id_aluop=ALU_OR; 3'b111:id_aluop=ALU_AND;
              3'b001:begin id_aluop=ALU_SLL; id_imm={27'd0,ifid_instr[24:20]}; end
              3'b101:begin id_aluop=ifid_instr[30]?ALU_SRA:ALU_SRL; id_imm={27'd0,ifid_instr[24:20]}; end
            endcase
          end
          7'b0000011: begin id_regwrite=1; id_memread=1; id_memtoreg=1; id_alusrc=1; id_aluop=ALU_ADD; id_imm={{20{ifid_instr[31]}},ifid_instr[31:20]}; end
          7'b0100011: begin id_memwrite=1; id_alusrc=1; id_aluop=ALU_ADD; id_imm={{20{ifid_instr[31]}},ifid_instr[31:25],ifid_instr[11:7]}; end
          7'b1100011: begin id_branch=1; id_imm={{19{ifid_instr[31]}},ifid_instr[31],ifid_instr[7],ifid_instr[30:25],ifid_instr[11:8],1'b0}; end
          7'b1101111: begin id_jal=1; id_regwrite=1; id_imm={{11{ifid_instr[31]}},ifid_instr[31],ifid_instr[19:12],ifid_instr[20],ifid_instr[30:21],1'b0}; end
          7'b1100111: begin id_jalr=1; id_regwrite=1; id_alusrc=1; id_imm={{20{ifid_instr[31]}},ifid_instr[31:20]}; end
          7'b0110111: begin id_lui=1; id_regwrite=1; id_alusrc=1; id_aluop=ALU_COPY_B; id_imm={ifid_instr[31:12],12'b0}; end
          7'b0010111: begin id_auipc=1; id_regwrite=1; id_alusrc=1; id_aluop=ALU_ADD; id_imm={ifid_instr[31:12],12'b0}; end
        endcase
    end

    reg idex_valid, idex_regwrite, idex_memread, idex_memwrite, idex_memtoreg, idex_alusrc;
    reg idex_branch, idex_jal, idex_jalr, idex_lui, idex_auipc, idex_pred_taken;
    reg [31:0] idex_pc, idex_rs1_data, idex_rs2_data, idex_imm, idex_pred_target;
    reg [4:0] idex_rs1, idex_rs2, idex_rd;
    reg [2:0] idex_funct3;
    reg [3:0] idex_aluop;

    reg exmem_valid, exmem_regwrite, exmem_memread, exmem_memwrite, exmem_memtoreg, exmem_link;
    reg [31:0] exmem_alu_result, exmem_store_data, exmem_pc4;
    reg [4:0] exmem_rd;
    reg [2:0] exmem_funct3;

    reg memwb_valid, memwb_regwrite, memwb_memtoreg;
    reg [31:0] memwb_alu_result, memwb_mem_data, memwb_pc4;
    reg [4:0] memwb_rd;
    reg memwb_link;
    wire [31:0] wb_data = memwb_link ? memwb_pc4 : (memwb_memtoreg ? memwb_mem_data : memwb_alu_result);

    // WB -> ID bypass.
    // If WB writes a register on the same clock edge that ID reads it,
    // feed the write-back value directly into Decode instead of allowing
    // ID/EX to capture the old register-file value.
    wire [31:0] id_rs1_data =
        (id_rs1 == 0) ? 32'd0 :
        (memwb_valid && memwb_regwrite && (memwb_rd != 0) && (memwb_rd == id_rs1))
            ? wb_data : regs[id_rs1];

    wire [31:0] id_rs2_data =
        (id_rs2 == 0) ? 32'd0 :
        (memwb_valid && memwb_regwrite && (memwb_rd != 0) && (memwb_rd == id_rs2))
            ? wb_data : regs[id_rs2];

    wire load_use_hazard = idex_valid && idex_memread && (idex_rd != 0) &&
                           ((idex_rd == id_rs1) || ((idex_rd == id_rs2) && (id_opcode != 7'b0010011) && (id_opcode != 7'b0000011) && (id_opcode != 7'b1100111)));

    reg [31:0] ex_a, ex_b_raw;
    always @(*) begin
      ex_a=idex_rs1_data; ex_b_raw=idex_rs2_data;
      if (exmem_valid && exmem_regwrite && exmem_rd!=0 && exmem_rd==idex_rs1) ex_a=exmem_alu_result;
      else if (memwb_valid && memwb_regwrite && memwb_rd!=0 && memwb_rd==idex_rs1) ex_a=wb_data;
      if (exmem_valid && exmem_regwrite && exmem_rd!=0 && exmem_rd==idex_rs2) ex_b_raw=exmem_alu_result;
      else if (memwb_valid && memwb_regwrite && memwb_rd!=0 && memwb_rd==idex_rs2) ex_b_raw=wb_data;
    end
    wire [31:0] ex_operand_a = idex_auipc ? idex_pc : ex_a;
    wire [31:0] ex_operand_b = idex_alusrc ? idex_imm : ex_b_raw;
    reg [31:0] ex_alu_result;
    always @(*) begin
      case(idex_aluop)
        ALU_ADD: ex_alu_result=ex_operand_a+ex_operand_b; ALU_SUB:ex_alu_result=ex_operand_a-ex_operand_b;
        ALU_SLL: ex_alu_result=ex_operand_a << ex_operand_b[4:0];
        ALU_SLT: ex_alu_result=($signed(ex_operand_a)<$signed(ex_operand_b))?1:0;
        ALU_SLTU:ex_alu_result=(ex_operand_a<ex_operand_b)?1:0;
        ALU_XOR: ex_alu_result=ex_operand_a^ex_operand_b; ALU_SRL:ex_alu_result=ex_operand_a>>ex_operand_b[4:0];
        ALU_SRA: ex_alu_result=$signed(ex_operand_a)>>>ex_operand_b[4:0]; ALU_OR:ex_alu_result=ex_operand_a|ex_operand_b;
        ALU_AND: ex_alu_result=ex_operand_a&ex_operand_b; ALU_COPY_B:ex_alu_result=ex_operand_b;
        default: ex_alu_result=0;
      endcase
    end
    reg ex_branch_taken;
    always @(*) begin
      case(idex_funct3)
        3'b000:ex_branch_taken=(ex_a==ex_b_raw); 3'b001:ex_branch_taken=(ex_a!=ex_b_raw);
        3'b100:ex_branch_taken=($signed(ex_a)<$signed(ex_b_raw)); 3'b101:ex_branch_taken=($signed(ex_a)>=$signed(ex_b_raw));
        3'b110:ex_branch_taken=(ex_a<ex_b_raw); 3'b111:ex_branch_taken=(ex_a>=ex_b_raw);
        default:ex_branch_taken=0;
      endcase
    end
    wire ex_actual_taken = idex_jal | idex_jalr | (idex_branch & ex_branch_taken);
    wire [31:0] ex_actual_target = idex_jalr ? ((ex_a + idex_imm) & 32'hfffffffe) : (idex_pc + idex_imm);
    wire ex_mispredict = idex_valid && ((ex_actual_taken != idex_pred_taken) || (ex_actual_taken && idex_pred_taken && ex_actual_target != idex_pred_target));
    wire [31:0] ex_recovery_pc = ex_actual_taken ? ex_actual_target : (idex_pc + 32'd4);

    branch_predictor_2bit bp(.clk(clk),.reset(reset),.query_pc(pc),.predict_taken(bp_taken),
      .update_en(idex_valid && idex_branch),.update_pc(idex_pc),.actual_taken(ex_branch_taken));

    assign dmem_addr = exmem_alu_result;
    assign dmem_wdata = exmem_store_data;
    assign dmem_we = exmem_valid && exmem_memwrite;
    assign dmem_be = 4'b1111;

    always @(posedge clk) begin
      if (reset) begin
        pc<=0; ifid_valid<=0; idex_valid<=0; exmem_valid<=0; memwb_valid<=0;
        for(i=0;i<32;i=i+1) regs[i]<=0;
      end else begin
        if (memwb_valid && memwb_regwrite && memwb_rd!=0) regs[memwb_rd] <= wb_data;
        regs[0] <= 0;

        memwb_valid<=exmem_valid; memwb_regwrite<=exmem_regwrite; memwb_memtoreg<=exmem_memtoreg;
        memwb_alu_result<=exmem_alu_result; memwb_mem_data<=dmem_rdata; memwb_rd<=exmem_rd; memwb_pc4<=exmem_pc4;
        memwb_link<=exmem_link;

        exmem_valid<=idex_valid; exmem_regwrite<=idex_regwrite; exmem_memread<=idex_memread; exmem_memwrite<=idex_memwrite;
        exmem_memtoreg<=idex_memtoreg; exmem_alu_result<=ex_alu_result; exmem_store_data<=ex_b_raw; exmem_rd<=idex_rd;
        exmem_pc4<=idex_pc+4; exmem_funct3<=idex_funct3; exmem_link<=idex_jal||idex_jalr;

        if (ex_mispredict) begin
          pc<=ex_recovery_pc; ifid_valid<=0; idex_valid<=0;
        end else if (load_use_hazard) begin
          pc<=pc; ifid_valid<=ifid_valid; idex_valid<=0;
        end else begin
          pc<=predicted_next_pc;
          ifid_valid<=1; ifid_pc<=pc; ifid_instr<=imem_rdata; ifid_pred_taken<=if_pred_taken; ifid_pred_target<=if_pred_target;
          idex_valid<=ifid_valid; idex_pc<=ifid_pc; idex_rs1_data<=id_rs1_data; idex_rs2_data<=id_rs2_data;
          idex_rs1<=id_rs1; idex_rs2<=id_rs2; idex_rd<=id_rd; idex_funct3<=id_funct3; idex_aluop<=id_aluop; idex_imm<=id_imm;
          idex_regwrite<=id_regwrite; idex_memread<=id_memread; idex_memwrite<=id_memwrite; idex_memtoreg<=id_memtoreg;
          idex_alusrc<=id_alusrc; idex_branch<=id_branch; idex_jal<=id_jal; idex_jalr<=id_jalr; idex_lui<=id_lui; idex_auipc<=id_auipc;
          idex_pred_taken<=ifid_pred_taken; idex_pred_target<=ifid_pred_target;
        end
      end
    end
endmodule
