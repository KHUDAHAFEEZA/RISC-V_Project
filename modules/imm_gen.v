// imm_gen.v — handles I, B, J immediates (sign-extended)

module imm_gen (
    input  [31:0] instr,
    output reg [31:0] imm_out
);
    wire [6:0] opcode = instr[6:0];

    always @(*) begin
        case (opcode)
            7'b0010011,      // I-type ALU
            7'b0000011,      // LW
            7'b1100111: begin// JALR
                // I-imm: [31:20]
                imm_out = {{20{instr[31]}}, instr[31:20]};
            end
            7'b0100011: begin // S-type (SW) if you need it elsewhere
                // S-imm: [31:25|11:7]
                imm_out = {{20{instr[31]}}, instr[31:25], instr[11:7]};
            end
            7'b1100011: begin // B-type (branches)
                // B-imm: [31|7|30:25|11:8] << 1
                imm_out = {{19{instr[31]}},
                           instr[31], instr[7], instr[30:25], instr[11:8], 1'b0};
            end
            7'b1101111: begin // J-type (JAL)
                // J-imm: [31|19:12|20|30:21] << 1
                imm_out = {{11{instr[31]}},
                           instr[31], instr[19:12], instr[20], instr[30:21], 1'b0};
            end
            default: begin
                imm_out = 32'd0;
            end
        endcase
    end
endmodule