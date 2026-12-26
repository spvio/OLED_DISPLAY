// ZedBoard ties OLED chip select low. Keep SCLK low between transfers.
module spi(
    input   logic start,
    input   logic clk,
    input   logic rst,
    input   logic data,
    output  logic oled_sclk,
    output  logic oled_sdin,
    output  logic oled_dc,
    output  logic oled_res,
    output  logic oled_vbat,
    output  logic shift_en
);
    parameter clk_div = 5;
    parameter sync = 2'b01;
    parameter hold = 2'b10;

    logic[1:0] state;
    logic[2:0] counter_clk;
    logic[3:0] counter_hold;

    always_ff@(posedge clk) begin : clk_generation
        if(rst || !start) begin
            counter_clk <= 0;
            oled_sclk <= 1'b0;
        end
        else begin
            if(counter_clk != clk_div - 1) begin
                counter_clk <= counter_clk + 1;
            end
            else begin
                counter_clk <= 0;
                oled_sclk <= ~oled_sclk;
            end
        end
    end

    always_ff@(posedge clk) begin : data_send
        if(rst || !start) begin
            state <= sync;
            counter_hold <= 0;
            oled_sdin <= 1'b0;
        end
        else begin
            case(state)
                sync: begin
                    // Set up bit 7 before the first rising edge.
                    oled_sdin <= data;
                    if(counter_hold != clk_div - 1) counter_hold <= counter_hold + 1;
                    else begin
                        counter_hold <= 0;
                        state <= hold;
                    end
                end

                hold: begin
                    // Init shifts on the falling edge. Load its new bit one clk later.
                    if(counter_hold == clk_div) oled_sdin <= data;
                    if(counter_hold != 2 * clk_div - 1) counter_hold <= counter_hold + 1;
                    else counter_hold <= 0;
                end
            endcase
        end
    end

    assign shift_en = !rst && start && (state == hold) && (counter_hold == clk_div - 1);
endmodule
