// Standalone ZedBoard test: draw one 128x32 frame from the initialized BRAM.
//DOUBLE CHECK TS TOP MODULE
module oled_frame_test(
    input  wire clk,
    output wire init_done, // LD0 indicates the complete frame was sent.
    output wire oled_sclk,
    output wire oled_sdin,
    output wire oled_dc,
    output wire oled_res,
    output wire oled_vdd,
    output wire oled_vbat
);
    logic [15:0] startup_reset = 16'hFFFF;
    always_ff @(posedge clk)
        startup_reset <= {startup_reset[14:0], 1'b0};
    wire rst = startup_reset[15];

    typedef enum logic [2:0] {WAIT_INIT, WINDOW, WAIT_RAM, WAIT_READER, LOAD, SEND, SHOW, FINISHED} state_t;
    state_t state;
    logic [8:0] byte_index;
    // Horizontal addressing, columns 0..127, pages 0..3.
    localparam logic [63:0] commands = 64'h20_00_21_00_7F_22_00_03;
    wire delay_done, pix_en, read_en;
    wire [7:0] data_stream;
    wire sending = (state == SEND);
    // A4 resumes display from GDDRAM after A5.
    wire [7:0] pixel_data = state == WINDOW ? commands[63 - 8*byte_index[2:0] -: 8] :
                            sending ? data_stream : 8'hA4;

    spi_top controller(
        .clk, .rst, .delay_done, .init_done(),
        .pixel_start(state == WINDOW || sending || state == SHOW),
        .pixel_dc(sending), .pixel_data, .pix_en,
        .oled_sclk, .oled_sdin, .oled_dc, .oled_res, .oled_vdd, .oled_vbat
    );

    oled_ram #(.INIT_FILE("mac_debug.mem")) frame(
        .clk, .rst, .delay_done, .new_val(sending && pix_en),
        .mode(2'b00), .wr_en(1'b0), .wr_addr(9'd0), .wr_data(8'd0),
        .data_stream, .read_en
    );

    always_ff @(posedge clk) begin
        if (rst) begin
            state <= WAIT_INIT;
            byte_index <= 0;
        end else begin
            case (state)
                WAIT_INIT: if (delay_done) state <= WINDOW;
                WINDOW: if (pix_en) begin
                    if (byte_index == 7) begin
                        byte_index <= 0;
                        state <= LOAD;
                    end else byte_index <= byte_index + 1'b1;
                end
                // Address changes on pix_en. Allow BRAM and the reader register
                // one clock each before loading the next byte.
                WAIT_RAM: state <= WAIT_READER;
                WAIT_READER: state <= LOAD;
                LOAD: if (read_en) state <= SEND;
                SEND: if (pix_en) begin
                    if (byte_index == 511) begin
                        state <= SHOW;
                    end else begin
                        byte_index <= byte_index + 1'b1;
                        state <= WAIT_RAM;
                    end
                end
                SHOW: if (pix_en) state <= FINISHED;
                FINISHED: state <= FINISHED;
            endcase
        end
    end

    assign init_done = (state == FINISHED);
endmodule
