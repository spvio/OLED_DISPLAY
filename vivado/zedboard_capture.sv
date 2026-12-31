// ZedBoard BTNL (N15) connects directly to the programmable logic.
module zedboard_capture #(
    parameter integer DEBOUNCE_CYCLES = 1_000_000
)(
    input wire clk, btnl, btnr,
    input wire [7:0] sw,
    output wire init_done, oled_sclk, oled_sdin, oled_dc, oled_res, oled_vdd, oled_vbat
);
    display_top #(.DEBOUNCE_CYCLES(DEBOUNCE_CYCLES)) capture(
        .clk, .capture(btnl), .del(btnr), .sw, .init_done, .oled_sclk, .oled_sdin, .oled_dc,
        .oled_res, .oled_vdd, .oled_vbat
    );
endmodule
