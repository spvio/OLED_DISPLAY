// ZedBoard OLED startup using the 100 MHz system clock.
module delay(
    input   logic shift_en,
    input   logic oled_sclk,
    input   logic rst,
    input   logic oled_rst,
    output  logic oled_dc,
    output  logic oled_vdd,
    output  logic oled_vbat,
    output  logic delay_done,
    output  logic start,
    output  logic data,
    input   logic clk
);
parameter delay  = 2'b00;
parameter c_done = 2'b01;
parameter led_rst = 2'b10;
localparam logic [1:0] done = 2'b11;
parameter off = 8'hAE;

logic[1:0] state;
logic[23:0] counter;
logic[7:0] shift_register;
logic ss;  // Select the first or second 1 ms delay
logic prev_oled_rst;

always_ff@(posedge clk) begin
    if(rst) begin
        counter   <= 0;
        state     <= delay;
        oled_vdd  <= 1'b0;  // active low
        oled_vbat <= 1'b1;
        ss        <= 1'b1;
        start     <= 1'b0;
        prev_oled_rst <= 1'b1;
    end
    else begin
        case(state)
            delay: begin
                if(counter == 99_999) begin // wait 1 ms
                    counter <= 0;
                    shift_register <= off;
                    oled_dc <= 1'b0;
                    state <= ss ? led_rst : c_done;
                end
                else counter <= counter + 1;
            end

            led_rst: begin
                if(prev_oled_rst == 1'b0 && oled_rst == 1'b1) begin
                    state <= delay;
                    ss    <= 1'b0;
                end
                prev_oled_rst <= oled_rst;
            end

            c_done: begin
                start <= 1'b1;
                if(counter == 8) begin
                    start <= 1'b0;
                    state <= done;
                end
                else if(shift_en) begin
                    shift_register <= {shift_register[6:0], 1'b0}; // pad with 0
                    counter <= counter + 1;
                end
            end

            done: start <= 1'b0;
        endcase
    end
end

assign delay_done = (state == done);
assign data = shift_register[7];
endmodule
