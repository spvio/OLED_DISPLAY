
/* for the zedboard the cs is always low


*/
module spi(
    input   logic clk,
    input   logic rst,
    input   logic data,
    output  logic oled_sclk,
    output  logic oled_sdin,
    output  logic oled_dc,
    output  logic oled_res,
    output  logic oled_vbat
    );

    parameter clk_div = 5;
    parameter sync = 2'b01;
    parameter hold = 2'b10;
    
    logic[1:0] state;
    logic[2:0] counter_clk;
    logic[3:0] counter_hold;


    always_ff@(posedge clk) begin : clk_generation 
        if(rst) begin
            counter_clk <= 0;
            oled_sclk <= 1'b1;
        end

        else begin 
            if(counter_clk != 4) begin 
                counter_clk <= counter_clk + 1;
            end
            else begin 
                counter_clk <= 0;
                oled_sclk <= ~oled_sclk;
            end
        end
    end



    always_ff@(posedge clk) begin : data_send
        if(rst) begin 
            state <= sync;
            counter_hold <= 0;
        end

        else begin 
            case(state) 
                sync: begin
                    if(counter_hold != 4) counter_hold <= counter_hold + 1;
                    else begin 
                        counter_hold <= 0;
                        state <= hold;
                        oled_sdin <= data;
                    end
                end

                hold: begin 
                    if(counter_hold != 9) counter_hold <= counter_hold + 1;
                    else begin 
                        counter_hold <= 0;
                        oled_sdin    <= data; 
                    end
                end
            endcase
        end
        


    end



endmodule 
