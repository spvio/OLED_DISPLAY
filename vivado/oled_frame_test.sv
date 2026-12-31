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
    display_top #(.FRAME_DEMO(1)) display(
        .clk, .sw(8'd0), .capture(1'b0), .del(1'b0), .init_done,
        .oled_sclk, .oled_sdin, .oled_dc, .oled_res, .oled_vdd, .oled_vbat
    );
endmodule
