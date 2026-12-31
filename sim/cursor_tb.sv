// Run with mac_debug.mem in the simulation directory. Override SRC and DST
// with the expected linear start addresses (page * 128 + column).
module cursor_tb #(parameter integer SRC = 48, DST = 304);
    logic clk = 0, next_line = 0;
    always #5 clk = ~clk;
    wire init_done, busy, oled_sclk, oled_sdin, oled_dc;
    oled_display dut(
        .clk, .next_line, .digit_pos(5'd0), .display_byte(8'h5A), .column(), .byte_done(),
        .busy, .init_done, .oled_sclk, .oled_sdin, .oled_dc,
        .oled_res(), .oled_vdd(), .oled_vbat()
    );

    integer bits = 0;
    logic [95:0] stream;
    always @(posedge oled_sclk) if (init_done) begin
        if (oled_dc !== (bits >= 48)) $fatal(1, "Unexpected D/C");
        stream = {stream[94:0], oled_sdin};
        bits = bits + 1;
    end

    integer pos;
    logic [7:0] x, y;
    initial begin
        force dut.controller.startup.delay_limit = 24'd10;
        wait (init_done);
        for (integer i = 0; i < 25; i++) begin
            pos = (i % 24 < 12 ? SRC : DST) + 6 * (i % 12);
            x = pos % 128;
            y = pos / 128;
            @(negedge clk);
            bits = 0;
            next_line = 1;
            @(negedge clk);
            next_line = 0;
            wait (!busy);
            if (bits != 96 || stream !== {8'h21, x, x + 8'd5, 8'h22, y, y, 48'h5A5A5A5A5A00})
                $fatal(1, "Digit %0d expected (%0d,%0d), got %h", i, x, y, stream);
        end
        $display("PASS: both MAC fields and wrap (starts %0d and %0d)", SRC, DST);
        $finish;
    end
    initial #2000000 $fatal(1, "Timeout");
endmodule
