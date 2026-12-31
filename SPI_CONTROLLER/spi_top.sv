module spi_top(
    input  logic clk,
    input  logic rst,
    input  logic pixel_start,
    input  logic [7:0] pixel_data,
    input  logic pixel_dc,
    input  logic frame_shown, // A4 completed after loading the base frame
    input  logic update_start,
    input  logic [7:0] update_data,
    input  logic update_dc,
    output logic disp,
    output logic init_done,
    output logic oled_sclk,
    output logic oled_sdin,
    output logic oled_dc,
    output logic oled_res,
    output logic oled_vdd,
    output logic oled_vbat,
    output logic delay_done, // One-cycle pulse for the frame reader
    output logic pix_en      // One pulse per completed pixel byte
);


    typedef enum logic [1:0] {INIT, LD_FRAME, DISP} phase_t;
    phase_t state;
    logic init_start, init_dc, byte_done;
    logic [7:0] init_data;

    always_ff @(posedge clk) begin
        if (rst) state <= INIT;
        else case (state)
            INIT: if (delay_done) state <= LD_FRAME;
            LD_FRAME: if (frame_shown) state <= DISP;
            DISP: state <= DISP;
            default: state <= INIT;
        endcase
    end

    assign disp = state == DISP;
    wire start = disp ? update_start : pixel_start;
    wire [7:0] data = disp ? update_data : pixel_data;

    delay startup(
        .clk, .rst, .oled_rst(1'b1), .oled_sclk,
        .byte_done(byte_done && !init_done),
        .start(init_start), .data(init_data), .oled_dc(init_dc),
        .oled_vdd, .oled_vbat, .oled_res, .init_done, .delay_done
    );


    spi master(
        .clk, .rst,
        .start(init_done ? start : init_start),
        .data(init_done ? data : init_data),
        .oled_sclk, .oled_sdin, .pix_en(byte_done),
        .oled_dc(), .oled_res(), .oled_vbat()
    );
    
    assign oled_dc = init_done ? (disp ? update_dc : pixel_dc) : init_dc;
    assign pix_en = init_done && byte_done;
endmodule
