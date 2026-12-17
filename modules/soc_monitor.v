// soc_monitor.v
module soc_monitor(
    input clk,
    input rst,
    input [31:0] pc,
    input [31:0] instr,
    input [31:0] dmem_addr,
    input [31:0] dmem_wdata,
    input dmem_we,
    input [31:0] reg_x1,
    input [31:0] reg_x2,
    input [31:0] reg_x3,
    input [31:0] reg_x4,
    input [31:0] reg_x5,
    input [31:0] reg_x6,
    input [31:0] reg_x7
);

always @(posedge clk) begin
    if (!rst) begin
        $display("PC=%h | INSTR=%h", pc, instr);

        // show register state (partial)
        $display("x1=%h x2=%h x3=%h x4=%h x5=%h x6=%h x7=%h", 
                  reg_x1, reg_x2, reg_x3, reg_x4, reg_x5, reg_x6, reg_x7);

        // show DMEM activity
        if (dmem_we)
            $display("SW: MEM[%h] <= %h", dmem_addr, dmem_wdata);
    end
end

endmodule