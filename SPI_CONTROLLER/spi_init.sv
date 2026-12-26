//have to wait 1ms
module delay( 
    input   logic oled_sclk,
    input   logic on,
    input   logic oled_rst,
    output  logic oled_dc,
    output  logic oled_sdin,
    output  logic oled_vdd,
    output  logic delay_done

);
parameter delay  = 2'b00;
parameter c_done = 2'b01;
parameter rst    = 2'b10;
parameter off = 8'hAE;
assign    oled_vdd = on;




logic[1:0] state;
logic[23:0] counter; 
logic[7:0]  shift_register;
logic prev_oled_rst;


always_ff@(posedge oled_sclk) begin
    case(state)
        delay: begin
            if(counter == 9_999) begin 
                counter <= 0;
                shift_register <= off;
                oled_dc        <= 1'b0; //its a command 
                state <= c_done

            end
            else counter <= counter + 1;
        end

        c_done: begin 
            if(counter == 8) state <= rst;

            else begin
                oled_sdin <= shift_register[7];
                shift_register <= {shift_register[6:0], 1'b0}; //pad with 0
                counter <= counter + 1;
            end        
        end

        rst: begin 
            if(prev_oled_rst == 1'b1 && oled_rst == 1'b0) delay_done = 1'b1;
            prev_oled_rst <= oled_rst;
        end
         
    endcase



end

endmodule 