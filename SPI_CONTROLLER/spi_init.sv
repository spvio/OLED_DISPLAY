// ZedBoard OLED startup using the 100 MHz system clock.
module delay(
    input   logic shift_en,
    input   logic oled_sclk,
    input   logic rst,
    input   logic oled_rst, // External active-low reset hold
    output  logic oled_dc,
    output  logic oled_vdd,
    output  logic oled_vbat,
    output  logic delay_done,
    output  logic start,
    output  logic data,
    output  logic init_done,
    input   logic clk,
    output  logic oled_res
);

/* Init commands: */
parameter charge_pump = 16'h8d_14;
parameter precharge   = 16'hd9_f1;
/* set VBAT */
parameter row_config  = 16'ha8_1f;
parameter rowphy_config = 16'hda_02;
parameter pixel_on      = 8'ha5;
parameter disp_on       = 8'haf;
parameter delay  = 3'b000;
parameter c_done = 3'b001;
parameter led_rst = 3'b010;
parameter init_sequence = 3'b011;
localparam done = 3'b100;
parameter off = 8'hAE;


wire [7:0] init_bytes [0:9];

logic[2:0] state;
logic[23:0] counter;
logic[7:0] shift_register;
logic[1:0] ss;  // Select the delay phase
logic[3:0] byte_index;
logic[23:0] delay_limit;

always_ff@(posedge clk) begin
    if(rst) begin
        counter   <= 0;
        state     <= delay;
        oled_vdd  <= 1'b0;  // active low
        oled_vbat <= 1'b1;
        ss        <= 0;
        start     <= 1'b0;
        oled_res  <= 1'b1;
        oled_dc   <= 1'b0;
        shift_register <= 0;
        byte_index    <= 0;
        delay_limit   <= 99_999;
        init_done     <= 1'b0;
        delay_done    <= 1'b0;
    end
    else begin
        case(state)
            delay: begin
                start <= 1'b0;
                if(counter == delay_limit) begin
                    counter <= 0;
                    case(ss)
                        0: begin // VDD has stabilized
                            oled_res <= 1'b0;
                            state <= led_rst;
                        end
                        1: begin // 1 ms since reset release
                            shift_register <= off;
                            state <= c_done;
                        end
                        2: begin // Resume after VBAT stabilizes
                            shift_register <= init_bytes[byte_index];
                            state <= init_sequence;
                        end
                    endcase
                end
                else counter <= counter + 1;
            end

            led_rst: begin
                // Generate a full 1 ms reset even if an external pulse ended early.
                if(counter != 99_999) counter <= counter + 1;
                else if(oled_rst) begin
                    oled_res <= 1'b1;
                    counter <= 0;
                    state <= delay;
                    ss    <= 1;
                end
            end

            c_done: begin
                start <= 1'b1;
                if(shift_en && counter == 7) begin
                    state <= init_sequence;
                    shift_register <= init_bytes[byte_index];
                    counter <= 0;
                end
                else if(shift_en) begin
                    shift_register <= {shift_register[6:0], 1'b0};
                    counter <= counter + 1;
                end
            end

            init_sequence: begin
                start <= 1'b1;
                // Load the next byte on the eighth falling edge, before SDIN updates.
                if(shift_en && counter == 7) begin
                    counter <= 0;
                    if(byte_index == 3) begin // F1 sent
                        start <= 1'b0;
                        oled_vbat <= 1'b0;
                        state <= delay;
                        delay_limit <= 9_999_999; //100 ms delay
                        ss    <= 2;
                        byte_index <= 4;
                    end
                    else if(byte_index == 9) begin
                        start <= 1'b0;
                        state <= done;
                        init_done <= 1'b1;
                        delay_done <= 1'b1;
                    end
                    else begin
                        byte_index <= byte_index + 1;
                        shift_register <= init_bytes[byte_index + 1];
                    end
                end
                else if(shift_en) begin
                    shift_register <= {shift_register[6:0], 1'b0};
                    counter <= counter + 1;
                end

            end

            done: delay_done <= 1'b0;
        endcase
    end
end

assign data = shift_register[7];

//wires of constant values..
assign init_bytes = '{
    charge_pump[15:8],   charge_pump[7:0],
    precharge[15:8],     precharge[7:0],
    row_config[15:8],    row_config[7:0],
    rowphy_config[15:8], rowphy_config[7:0],
    pixel_on, disp_on
};

endmodule
