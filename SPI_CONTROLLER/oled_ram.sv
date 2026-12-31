
//1. MAC_SRC ADDRESS DEBUG
//2. MAC_DST ADDRESS DEBUG
//3. TX v RX
// A 128x32 monochrome frame contains 512 bytes, including any FF pixel bytes.
module load_frame #(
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
    output logic read_en,
    output logic [7:0] src_pos, dst_pos,
    output logic frame_done
);


parameter idle                  = 2'b00;
parameter start                 = 2'b01;
parameter done                  = 2'b10;
parameter logic [1:0] mac_debug = 2'b00;
logic [ADDR_WIDTH-1:0] start_addr;
logic[1:0] state;
logic[8:0] frame_counter; // Zero-based index of the byte being sent
assign frame_done = (state == done);

// Each field has two pages. Bit 7 selects the second page if the label
// leaves fewer than 72 columns for the twelve hexadecimal digits.
wire [6:0] col = frame_counter[6:0];
wire [7:0] after_label = col >= 54 ? 8'd128 : (col / 6 + 1) * 6;

// Select the base address without driving the running address twice.
always_comb begin
    unique case(mode)
        mac_debug: start_addr = '0;
        default:   start_addr = '0;
    endcase
end

always_ff@(posedge clk) begin
    if(rst) begin
        src_pos <= 0;
        dst_pos <= 0;
        addr <= start_addr;
        state <= idle;
        read_en <= 1'b0;
        frame_counter <= '0;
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
                // Each page is 128 columns. Round the last lit column of
                // each label up to the next six-column character boundary.
                if (mode == mac_debug && data_stream != 0) begin
                    case (frame_counter[8:7])
                        2'd0: src_pos <= after_label;
                        2'd2: dst_pos <= after_label;
                        default: ;
                    endcase
                end
                if(frame_counter == 9'd511) begin
                    read_en <= 1'b0;
                    state <= done;
                end
                else begin
                    addr <= addr + 1'b1;
                    frame_counter <= frame_counter + 1'b1;
                end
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
    output logic read_en,
    output logic [7:0] src_pos, dst_pos,
    output logic frame_done
);
    logic [ADDR_WIDTH-1:0] addr;
    logic [7:0] mem_byte;

    bram #(.ADDR_WIDTH(ADDR_WIDTH), .DATA_WIDTH(8), .INIT_FILE(INIT_FILE)) frame_buffer(
        .clk, .wr_en, .wr_addr, .wr_data,
        .rd_addr(addr), .rd_data(mem_byte)
    );

    load_frame #(.ADDR_WIDTH(ADDR_WIDTH)) reader(
        .clk, .rst, .delay_done, .new_val, .mode, .mem_byte, .addr, .data_stream, .read_en, .src_pos, .dst_pos, .frame_done
    );
endmodule
