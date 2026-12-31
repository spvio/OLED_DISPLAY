module spi_top #(
    parameter INIT_FILE = "mac_debug.mem",
    parameter bit ALL_ON = 0
)(
    input wire clk, rst, request,
    input wire [6:0] col,
    input wire [1:0] page,
    input wire [7:0] display_byte,
    output wire [2:0] column,
    output wire [7:0] src_pos, dst_pos,
    output wire init_done, busy, digit_done,
    output wire oled_sclk, oled_sdin, oled_dc, oled_res, oled_vdd, oled_vbat
);
    typedef enum logic [1:0] {INIT, LD_FRAME, DISP} phase_t;
    phase_t state;
    wire init_start, init_dc, delay_done, byte_done;
    wire frame_start, frame_dc, frame_shown;
    wire update_start, update_dc;
    wire [7:0] init_data, frame_data, update_data;

    always_ff @(posedge clk) begin
        if (rst) state <= INIT;
        else case (state)
            INIT: if (delay_done) begin
                if (ALL_ON) state <= DISP;
                else state <= LD_FRAME;
            end
            LD_FRAME: if (frame_shown) state <= DISP;
            DISP: state <= DISP;
            default: state <= INIT;
        endcase
    end

    assign init_done = state == DISP;
    wire start = state == INIT ? init_start : state == LD_FRAME ? frame_start : update_start;
    wire [7:0] data = state == INIT ? init_data : state == LD_FRAME ? frame_data : update_data;
    assign oled_dc = state == INIT ? init_dc : state == LD_FRAME ? frame_dc : update_dc;
    assign digit_done = init_done && update_dc && byte_done && column == 5;

    delay startup(
        .clk, .rst, .oled_rst(1'b1), .oled_sclk, .byte_done(byte_done && state == INIT),
        .start(init_start), .data(init_data), .oled_dc(init_dc),
        .oled_vdd, .oled_vbat, .oled_res, .init_done(), .delay_done
    );

    oled_ram #(.INIT_FILE(INIT_FILE)) frame(
        .clk, .rst, .start(delay_done && !ALL_ON), .byte_done(byte_done && state == LD_FRAME),
        .frame_start, .frame_dc, .frame_data, .frame_shown, .src_pos, .dst_pos
    );

    active sender(
        .clk, .rst, .next_line(init_done && request && !ALL_ON), .page, .x_pos(col),
        .display_byte, .pix_en(init_done && byte_done), .o_data(update_data), .y_pos(),
        .c_d(update_dc), .pixel_start(update_start), .column, .busy
    );

    spi master(
        .clk, .rst, .start, .data, .oled_sclk, .oled_sdin, .pix_en(byte_done),
        .oled_dc(), .oled_res(), .oled_vbat()
    );
endmodule
