// Standalone ZedBoard test: draw one 128x32 frame from the initialized BRAM.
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
    // Demonstrate one register-fed update after the template is visible.
    // Column 48 follows the eight characters in "MAC_SRC:".
    wire [39:0] glyph;
    wire [2:0] column;
    wire byte_done;
    logic [7:0] display_byte;
    logic requested = 1'b0;
    decoder font(.i_ascii(4'hA), .o_ascii(glyph));
    always_ff @(posedge clk) begin
        if (init_done && !requested) begin
            requested <= 1'b1;
            display_byte <= glyph[39:32];
        end else if (byte_done && column < 4)
            display_byte <= glyph[31 - 8*column -: 8];
    end

    oled_display display(
        .clk, .init_done, .oled_sclk, .oled_sdin, .oled_dc, .oled_res, .oled_vdd, .oled_vbat,
        .next_line(init_done && !requested), .digit_pos(5'd0),
        .display_byte, .column, .busy(), .byte_done
    );
endmodule

// Pulse next_line when init_done && !busy. Supply column zero first, then
// advance the source register on byte_done. The sender adds the blank column.
module oled_display #(parameter bit INDEXED = 0) (
    input wire [4:0] digit_pos, // Optional absolute hex digit index, 0..23
    input wire clk,
    input wire next_line,
    input wire [7:0] display_byte,
    output wire [2:0] column,
    output wire busy, byte_done, init_done,
    output wire oled_sclk, oled_sdin, oled_dc, oled_res, oled_vdd, oled_vbat
);
    logic [15:0] startup_reset = 16'hFFFF;
    always_ff @(posedge clk)
        startup_reset <= {startup_reset[14:0], 1'b0};
    wire rst = startup_reset[15];

    typedef enum logic [2:0] {WAIT_INIT, WINDOW, WAIT_RAM, WAIT_READER, LOAD, SEND, SHOW, UPDATES} state_t;
    state_t state;
    logic [2:0] command_index;
    // Horizontal addressing, columns 0..127, pages 0..3.
    localparam logic [63:0] commands = 64'h20_00_21_00_7F_22_00_03;
    wire delay_done, pix_en, read_en, frame_done;
    wire [7:0] data_stream;
    wire sending = (state == SEND);
    // A4 resumes display from GDDRAM after A5.
    wire [7:0] frame_data = state == WINDOW ? commands[63 - 8*command_index -: 8] :
                            sending ? data_stream : 8'hA4;

    wire [7:0] src_pos, dst_pos;
    wire frame_shown = state == SHOW && pix_en;
    // Both automatic and register-addressed updates use the frame's label offsets.
    logic [4:0] cursor;
    wire [4:0] digit = INDEXED ? digit_pos : cursor;
    wire dst = digit >= 12;
    wire [7:0] base = dst ? dst_pos : src_pos;
    wire [1:0] page = {dst, base[7]};
    wire [6:0] x_pos = base[6:0] + (dst ? digit - 12 : digit) * 6;
    always_ff @(posedge clk) begin
        if (rst || frame_shown) cursor <= 0;
        else if (init_done && pix_en && column == 5)
            cursor <= cursor == 23 ? 0 : cursor + 1'b1;
    end

    wire update_start, update_dc;
    wire [7:0] update_data;
    wire frame_start = state == WINDOW || sending || state == SHOW;
    assign byte_done = init_done && update_dc && pix_en && column < 5;

    active sender(
        .clk, .rst, .next_line(init_done && next_line && digit < 24), .page, .x_pos, .display_byte,
        .pix_en(init_done && pix_en), .o_data(update_data), .y_pos(), .c_d(update_dc),
        .pixel_start(update_start), .column, .busy
    );

    spi_top controller(
        .clk, .rst, .delay_done, .init_done(),
        .pixel_start(frame_start), .pixel_dc(sending), .pixel_data(frame_data), .pix_en,
        .frame_shown, .update_start, .update_dc, .update_data, .disp(init_done),
        .oled_sclk, .oled_sdin, .oled_dc, .oled_res, .oled_vdd, .oled_vbat
    );

    oled_ram #(.INIT_FILE("mac_debug.mem")) frame(
        .clk, .rst, .delay_done, .new_val(sending && pix_en),
        .mode(2'b00), .wr_en(1'b0), .wr_addr(9'd0), .wr_data(8'd0),
        .data_stream, .read_en, .src_pos, .dst_pos, .frame_done
    );

    always_ff @(posedge clk) begin
        if (rst) begin
            state <= WAIT_INIT;
            command_index <= 0;
        end else begin
            case (state)
                WAIT_INIT: if (delay_done) state <= WINDOW;
                WINDOW: if (pix_en) begin
                    if (command_index == 7) state <= LOAD;
                    else command_index <= command_index + 1'b1;
                end

                // After pix_en the reader has either finished or advanced its address.
                // Allow one clock for BRAM and one for the reader's output register.
                WAIT_RAM: begin
                    if (frame_done) state <= SHOW;
                    else state <= WAIT_READER;
                end
                WAIT_READER: state <= LOAD;
                // The reader holds address zero until the first SEND completes.
                LOAD: if (read_en) state <= SEND;
                SEND: if (pix_en) state <= WAIT_RAM;
                SHOW: if (pix_en) state <= UPDATES;
                UPDATES: state <= UPDATES;
            endcase
        end
    end

endmodule
