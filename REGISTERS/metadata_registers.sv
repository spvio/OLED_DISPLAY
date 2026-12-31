// Capture the MAC byte slot with the data. Slots 0..5 are source, 6..11 destination.
module md_reg(
    input  logic clk, rst, capture,
    input  logic [3:0] write_ptr,
    output logic [7:0] metadata
);
    always_ff @(posedge clk) begin
        if (rst) metadata <= 0;
        else if (capture) metadata <= {4'b0, write_ptr};
    end
endmodule
