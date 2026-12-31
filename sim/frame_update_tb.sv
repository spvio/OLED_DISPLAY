// Run with the template copied to mac_debug.mem as in vivado_oled.tcl.
module frame_update_tb;
    logic clk = 0;
    always #5 clk = ~clk;
    wire init_done, oled_sclk, oled_sdin, oled_dc;
    oled_frame_test dut(.clk, .init_done, .oled_sclk, .oled_sdin, .oled_dc,
                        .oled_res(), .oled_vdd(), .oled_vbat());

    logic [7:0] frame [0:511];
    logic [7:0] serial;
    // A4 displays the frame, then set columns 48..53 on page 0 and draw A.
    localparam logic [103:0] tail = 104'hA4_213035220000_7E0909097E00;
    integer bits = 0;
    integer advances = 0;
    always @(posedge clk) if (dut.display.controller.update_dc && dut.display.controller.byte_done && dut.display.column < 5) advances <= advances + 1;
    always @(posedge oled_sclk) begin
        // Skip startup and window commands until the first data bit.
        if (oled_dc || bits > 0) begin
            if (init_done !== (bits >= 513*8)) $fatal(1, "Bad handoff at bit %0d", bits);
            if (oled_dc !== (bits < 512*8 || bits >= 519*8)) $fatal(1, "Bad D/C");
            serial = {serial[6:0], oled_sdin};
            if (bits % 8 == 7) begin
                if (bits < 512*8) begin
                    if (serial !== frame[bits/8]) $fatal(1, "Bad frame byte %0d", bits/8);
                end else if (serial !== tail[103 - 8*(bits/8-512) -: 8])
                    $fatal(1, "Bad command or update at byte %0d", bits/8);
            end
            bits = bits + 1;
        end
    end
    initial begin
        $readmemh("mac_debug.mem", frame);
        force dut.display.controller.startup.delay_limit = 24'd10;
        wait (init_done);
        repeat (1200) @(posedge clk);
        if (bits != 525*8 || advances != 5 || dut.display.busy || oled_sclk)
            $fatal(1, "Expected exactly one completed update");
        $display("PASS: frame, A4, address window and character");
        $finish;
    end
    initial #2000000 $fatal(1, "Timeout");
endmodule
