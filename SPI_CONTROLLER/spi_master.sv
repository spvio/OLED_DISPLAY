
/* for the zedboard the cs is always low


*/
module spi(
    input   logic clk,
    input   logic btn,
    output  logic oled_sclk,
    output  logic oled_sdin,
    output  logic oled_dc,
    output  logic oled_res,
    output  logic oled_vbat,
    );

    parameter clk_div 5;
    logic[2:0] counter

    always_ff@(posedge clk) begin : clk_generation 
        if(counter != 4) counter <= counter + 1;
        else begin 
            counter <= 0;
            oled_sclk <= ~oled_sclk;
        end
    end



endmodule 