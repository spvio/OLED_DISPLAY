module display_top #(
    parameter integer DEBOUNCE_CYCLES = 1_000_000,
    parameter INIT_FILE = "mac_debug.mem",
    parameter bit FRAME_DEMO = 0,
    parameter bit ALL_ON = 0
)(
    input wire clk, capture, del,
    input wire [7:0] sw,
    output wire init_done, oled_sclk, oled_sdin, oled_dc, oled_res, oled_vdd, oled_vbat
);
    logic [15:0] startup_reset = 16'hFFFF;
    always_ff @(posedge clk) startup_reset <= {startup_reset[14:0], 1'b0};
    wire rst = startup_reset[15];
    wire input_reset = rst || !init_done;
    wire [7:0] io_reg, src_pos, dst_pos;
    wire [6:0] col;
    wire [1:0] page;
    wire [3:0] digit;
    wire [39:0] glyph;
    wire [2:0] column;
    wire write_press, delete_press, request, deleting, digit_done, busy;
    wire [7:0] display_byte = deleting || column == 5 ? 8'h00 : glyph[39 - 8*column -: 8];

    ioreg #(.DEBOUNCE_CYCLES(DEBOUNCE_CYCLES)) switches(
        .clk, .rst(input_reset), .sw, .btn(capture), .io_reg, .capture(write_press)
    );
    ioreg #(.DEBOUNCE_CYCLES(DEBOUNCE_CYCLES)) erase(
        .clk, .rst(input_reset), .sw(8'd0), .btn(del), .io_reg(), .capture(delete_press)
    );

    display_controller editor(
        .clk, .rst(input_reset), .mode(!FRAME_DEMO && !ALL_ON), .disp_state(1'b1),
        .capture(write_press), .del(delete_press), .digit_done, .disp_reg(io_reg),
        .src_pos, .dst_pos, .request, .deleting, .col, .page, .digit
    );

    logic demo_sent;
    always_ff @(posedge clk) demo_sent <= init_done;
    decoder font(.i_ascii(FRAME_DEMO ? 4'hA : digit), .o_ascii(glyph));

    spi_top #(.INIT_FILE(INIT_FILE), .ALL_ON(ALL_ON)) controller(
        .clk, .rst, .request(FRAME_DEMO ? init_done && !demo_sent : request),
        .col(FRAME_DEMO ? src_pos[6:0] : col), .page(FRAME_DEMO ? {1'b0,src_pos[7]} : page),
        .display_byte, .column, .src_pos, .dst_pos, .init_done, .busy, .digit_done,
        .oled_sclk, .oled_sdin, .oled_dc, .oled_res, .oled_vdd, .oled_vbat
    );
endmodule
