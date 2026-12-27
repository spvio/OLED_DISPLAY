module spi_top(
    input  logic clk,
    input  logic rst,
    input  logic pixel_start,
    input  logic pixel_data,
    input  logic pixel_dc,
    output logic pixel_shift_en,
    output logic init_done,
    output logic oled_sclk,
    output logic oled_sdin,
    output logic oled_dc,
    output logic oled_res,
    output logic oled_vdd,
    output logic oled_vbat
);
    logic init_start, init_data, init_dc, shift_en;

    delay startup(
        .clk, .rst, .oled_rst(1'b1), .oled_sclk,
        .shift_en(shift_en && !init_done),
        .start(init_start), .data(init_data), .oled_dc(init_dc),
        .oled_vdd, .oled_vbat, .oled_res, .init_done, .delay_done()
    );

    // Switch owners after the last falling edge of the display-on command.
    assign oled_dc = init_done ? pixel_dc : init_dc;
    assign pixel_shift_en = init_done && shift_en;

    spi master(
        .clk, .rst,
        .start(init_done ? pixel_start : init_start),
        .data(init_done ? pixel_data : init_data),
        .oled_sclk, .oled_sdin, .shift_en,
        .oled_dc(), .oled_res(), .oled_vbat()
    );
endmodule
