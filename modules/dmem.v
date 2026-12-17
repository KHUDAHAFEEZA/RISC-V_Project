// dmem.v - Data Memory with Preloaded Array
module dmem (
    input         clk,
    input         mem_write,
    input         mem_read,
    input  [31:0] addr,
    input  [31:0] write_data,
    output reg [31:0] read_data
);

    // Memory: 256 words of 32-bit each
    reg [31:0] memory [0:255];

    // Preload 5 integers into memory at addresses 0x00–0x04
    initial begin
        memory[0] = 32'd1;
        memory[1] = 32'd2;
        memory[2] = 32'd3;
        memory[3] = 32'd4;
        memory[4] = 32'd5;
    end

    // Read logic
    always @(*) begin
        if (mem_read)
            read_data = memory[addr[9:2]];  
        else
            read_data = 32'b0;
    end

    // Write logic
    always @(posedge clk) begin
        if (mem_write)
            memory[addr[9:2]] <= write_data;
    end
endmodule