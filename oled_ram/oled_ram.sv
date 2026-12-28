
//1. MAC_SRC ADDRESS DEBUG
//2. MAC_DST ADDRESS DEBUG
//3. TX v RX
//4. need to keep track when addr is done reading.. have an instruction that means "end" - denote end of frame
module init_display #(
    parameter int ADDR_WIDTH = 9
) (

    input  logic clk,
    input  logic rst,
    input  logic delay_done,
    input  logic new_val,
    input  logic[1:0] mode,
    input  logic[7:0] mem_byte,
    output logic[ADDR_WIDTH-1:0] addr,
    output logic[7:0] data_stream,
    output logic read_en
);


parameter idle                  = 2'b00;
parameter start                 = 2'b01;
parameter done                  = 2'b10;
parameter logic [1:0] mac_debug = 2'b00;
logic [ADDR_WIDTH-1:0] start_addr;
logic[1:0] state;

// Select the base address without driving the running address twice.
always_comb begin
    unique case(mode)
        mac_debug: start_addr = '0;
        default:   start_addr = '0;
    endcase
end

always_ff@(posedge clk) begin
    if(rst) begin
        addr <= start_addr;
        state <= idle;
        read_en <= 1'b0;
    end
    else
    case(state)
        idle: begin
            if(delay_done) state <= start;
        end
        start: begin
            data_stream <= mem_byte;
            read_en     <= 1'b1;
            if(new_val) begin
                if(mem_byte != 8'hFF) addr <= addr + 1'b1;
                else state <= done;
            end
        end

        done: begin
            read_en <= 1'b0;
        end
    endcase
end

endmodule

module oled_ram #(
    parameter int ADDR_WIDTH = 9,
    parameter INIT_FILE = ""
) (
    input  logic clk,
    input  logic rst,
    input  logic delay_done,
    input  logic new_val,
    input  logic [1:0] mode,
    input  logic wr_en,
    input  logic [ADDR_WIDTH-1:0] wr_addr,
    input  logic [7:0] wr_data,
    output logic [7:0] data_stream,
    output logic read_en
);
    logic [ADDR_WIDTH-1:0] addr;
    logic [7:0] mem_byte;

    bram #(.ADDR_WIDTH(ADDR_WIDTH), .DATA_WIDTH(8), .INIT_FILE(INIT_FILE)) frame_buffer(
        .clk, .wr_en, .wr_addr, .wr_data,
        .rd_addr(addr), .rd_data(mem_byte)
    );

    init_display #(.ADDR_WIDTH(ADDR_WIDTH)) reader(
        .clk, .rst, .delay_done, .new_val, .mode, .mem_byte, .addr, .data_stream, .read_en
    );
endmodule
