// ZedBoard ties OLED chip select low. Keep SCLK low between transfers.
module spi(
    input   logic start,
    input   logic clk,
    input   logic rst,
    input   logic [7:0] data,
    output  logic oled_sclk,
    output  logic oled_sdin,
    output  logic oled_dc,
    output  logic oled_res,
    output  logic oled_vbat,
    output  logic pix_en
);
    parameter clk_div = 5;
    parameter sync = 2'b01;
    parameter hold = 2'b10;

    logic[1:0] state;
    logic[2:0] counter_clk;
    logic[2:0] pix_counter;
    logic[7:0] shift_register;
    logic shift_en;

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
            shift_register <= 0;
            pix_counter <= 0;
        end
        else begin
            case(state)
                sync: begin
                    // The sender presents a new byte after the previous pix_en.
                    shift_register <= data;
                    state <= hold;
                end

                hold: if(shift_en) begin
                    shift_register <= {shift_register[6:0], 1'b0};
                    pix_counter <= pix_counter + 1'b1;
                    if(pix_en) state <= sync;
                end
            endcase
        end
    end

    assign oled_sdin = shift_register[7];
    assign shift_en = !rst && start && oled_sclk && (counter_clk == clk_div - 1);
    assign pix_en   = shift_en && (pix_counter == 3'd7);
endmodule

