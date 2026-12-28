
//1. MAC_SRC ADDRESS DEBUG
//2. MAC_DST ADDRESS DEBUG
//3. TX v RX
module init_display #(ADDR_WIDTH) (
    input logic clk,
    input logic rst,
    input logic[7:0] addr
    input logic[1:0] mode,
    input logic[2:0] data_stream
);


parameter mac_debug = 0;

always_ff@(posedge clk) begin 
    if(rst) mode <= 1'b0;
end


//what address to read from
always_ff@(posedge clk) begin 
    case(mode)
        4'b0000: addr <= 8'b0;
        4'b0001: addr <= 



    endcase 



end








endmodule