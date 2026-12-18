module branch_predictor_2bit #(
    parameter ENTRIES = 64,
    parameter INDEX_BITS = 6
)(
    input clk,
    input reset,
    input [31:0] query_pc,
    output predict_taken,
    input update_en,
    input [31:0] update_pc,
    input actual_taken
);
    reg [1:0] bht [0:ENTRIES-1];
    integer i;
    wire [INDEX_BITS-1:0] qidx = query_pc[INDEX_BITS+1:2];
    wire [INDEX_BITS-1:0] uidx = update_pc[INDEX_BITS+1:2];
    assign predict_taken = bht[qidx][1];
    always @(posedge clk) begin
        if (reset) begin
            for (i = 0; i < ENTRIES; i = i + 1) bht[i] <= 2'b01;
        end else if (update_en) begin
            if (actual_taken) begin
                if (bht[uidx] != 2'b11) bht[uidx] <= bht[uidx] + 2'b01;
            end else begin
                if (bht[uidx] != 2'b00) bht[uidx] <= bht[uidx] - 2'b01;
            end
        end
    end
endmodule
