// Run from OLED_DISPLAY with the SPI master and decoder sources.
module send_tb;
    logic clk = 0, rst = 1, next_line = 0;
    logic [1:0] page;
    logic [6:0] x_pos;
    logic [3:0] digit;
    wire [39:0] glyph;
    decoder font(.i_ascii(digit), .o_ascii(glyph));
    wire [7:0] o_data;
    wire [2:0] column;
    logic [7:0] display_byte;
    wire pix_en, pixel_start, c_d, busy, sclk, sdin;
    // Model a source register that supplies one column at a time.
    always @(posedge clk) begin
        if (next_line) display_byte <= glyph[39:32];
        else if (c_d && pix_en) begin
            if (column < 4) display_byte <= glyph[31 - 8*column -: 8];
            else display_byte <= 8'hFF; // Sender must insert its own blank.
        end
    end
    always #5 clk = ~clk;

    active sender(.*,.y_pos());
    spi master(.clk, .rst, .start(pixel_start), .data(o_data), .pix_en,
               .oled_sclk(sclk), .oled_sdin(sdin), .oled_dc(), .oled_res(), .oled_vbat());

    // Each update sends six address bytes, five glyph columns and a spacer.
    localparam logic [191:0] expected = {
        48'h210005220000, 48'h426151494600, // 2
        48'h217A7F220303, 48'h7E0909097E00  // A
    };
    integer bits_seen = 0;
    always @(posedge sclk) begin
        if (sdin !== expected[191-bits_seen]) $fatal(1, "Bad bit %0d", bits_seen);
        if (c_d !== (bits_seen % 96 >= 48))
            $fatal(1, "Bad D/C at bit %0d", bits_seen);
        bits_seen = bits_seen + 1;
    end


    task automatic request(input logic [1:0] p, input logic [6:0] x, input logic [3:0] value);
        @(negedge clk);
        digit = value;
        page = p;
        x_pos = x;
        next_line = 1;
        @(negedge clk);
        next_line = 0;
        page = 'x;
        x_pos = 'x;
        wait (!busy);
    endtask

    initial begin
        repeat (2) @(negedge clk);
        rst = 0;
        request(0, 0, 4'h2);
        if (bits_seen != 96) $fatal(1, "First character");
        request(3, 122, 4'hA);
        if (bits_seen != 192) $fatal(1, "Second character");
        request(3, 123, 4'h0); // outside the display
        repeat (10) @(negedge clk);
        if (bits_seen != 192 || busy) $fatal(1, "Invalid position accepted");
        $display("PASS");
        $finish;
    end
    initial #40000 $fatal(1, "Timeout");
endmodule
