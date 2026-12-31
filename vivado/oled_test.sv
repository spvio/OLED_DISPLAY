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
    // Hold synchronous reset through the first 16 clocks after configuration.
    logic [15:0] startup_reset = 16'hFFFF;
    always_ff @(posedge clk)
        startup_reset <= {startup_reset[14:0], 1'b0};

    spi_top controller(
        .clk(clk), .rst(startup_reset[15]),
        .pixel_start(1'b0), .pixel_data(8'h00), .pixel_dc(1'b0),
        .frame_shown(1'b0), .update_start(1'b0), .update_data(8'h00), .update_dc(1'b0), .disp(),
        .pix_en(), .init_done, .delay_done(), .oled_sclk, .oled_sdin,
        .oled_dc, .oled_res, .oled_vdd, .oled_vbat
    );
endmodule
