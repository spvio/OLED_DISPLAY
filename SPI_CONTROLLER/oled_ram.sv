module oled_ram #(
    parameter INIT_FILE = "mac_debug.mem"
) (
    input wire clk, rst, start, byte_done,
    output wire frame_start, frame_dc, frame_shown,
    output wire [7:0] frame_data,
    output logic [7:0] src_pos, dst_pos
);
    typedef enum logic [2:0] {WAIT_INIT, WINDOW, LOAD, SEND, WAIT_RAM, WAIT_READER, SHOW, DONE} state_t;
    state_t state;
    localparam logic [63:0] commands = 64'h20_00_21_00_7F_22_00_03;
    logic [2:0] command_index;
    logic [8:0] addr;
    wire [7:0] mem_byte;
    logic [7:0] data_stream;

    wire [6:0] col = addr[6:0];
    wire [7:0] after_label = col >= 54 ? 8'd128 : (col / 6 + 1) * 6;

    bram #(.ADDR_WIDTH(9), .DATA_WIDTH(8), .INIT_FILE(INIT_FILE)) frame_buffer(
        .clk, .wr_en(1'b0), .wr_addr(9'd0), .wr_data(8'd0),
        .rd_addr(addr), .rd_data(mem_byte)
    );

    assign frame_start = state == WINDOW || state == SEND || state == SHOW;
    assign frame_dc = state == SEND;
    assign frame_data = state == WINDOW ? commands[63 - 8*command_index -: 8] :
                        state == SEND ? data_stream : 8'hA4;
    assign frame_shown = state == SHOW && byte_done;

    always_ff @(posedge clk) begin
        data_stream <= mem_byte;
        if (rst) begin
            state <= WAIT_INIT;
            command_index <= 0;
            addr <= 0;
            src_pos <= 0;
            dst_pos <= 0;
        end else case (state)
            WAIT_INIT: if (start) state <= WINDOW;
            WINDOW: if (byte_done) begin
                if (command_index == 7) state <= LOAD;
                else command_index <= command_index + 1'b1;
            end
            LOAD: state <= SEND;
            SEND: if (byte_done) begin
                if (data_stream != 0) begin
                    case (addr[8:7])
                        0: src_pos <= after_label;
                        2: dst_pos <= after_label;
                        default: ;
                    endcase
                end
                if (addr == 511) state <= SHOW;
                else begin
                    addr <= addr + 1'b1;
                    state <= WAIT_RAM;
                end
            end
            WAIT_RAM: state <= WAIT_READER;
            WAIT_READER: state <= LOAD;
            SHOW: if (byte_done) state <= DONE;
            DONE: state <= DONE;
        endcase
    end
endmodule
