// Standalone ZedBoard test: leave the OLED in entire-display-on mode (A5).
module oled_test(
    input  wire clk,
    output wire init_done,
    output wire oled_sclk,
    output wire oled_sdin,
    output wire oled_dc,
    output wire oled_res,
    output wire oled_vdd,
    output wire oled_vbat
);
    display_top #(.ALL_ON(1)) display(
        .clk, .sw(8'd0), .capture(1'b0), .del(1'b0), .init_done,
        .oled_sclk, .oled_sdin, .oled_dc, .oled_res, .oled_vdd, .oled_vbat
    );
endmodule
