
/*initializing the frame
-synchronous read_data, since spi_clk runs faster @10 MGHZ need a buffer


*/
module bram #(
    parameter int ADDR_WIDTH = 9,
    parameter int DATA_WIDTH = 8,
    parameter INIT_FILE = ""
) (
    input  logic                  clk,
    input  logic                  wr_en,
    input  logic [ADDR_WIDTH-1:0] wr_addr,
    input  logic [DATA_WIDTH-1:0] wr_data,
    input  logic [ADDR_WIDTH-1:0] rd_addr,
    output logic [DATA_WIDTH-1:0] rd_data
);
    (* ram_style = "block" *)
    logic [DATA_WIDTH-1:0] mem [0:(1 << ADDR_WIDTH)-1];

    if (INIT_FILE != "") begin : preload
        initial $readmemh(INIT_FILE, mem);
    end

    always_ff @(posedge clk) begin
        if (wr_en)
            mem[wr_addr] <= wr_data;
        rd_data <= mem[rd_addr];
    end
endmodule
