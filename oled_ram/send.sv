// Pulse next_line while idle after the base frame is displayed to draw one character.
// x_pos is the first pixel column (0..122). Supply display_byte for column 0 before draw.
// Advance the source register on c_d && pix_en. Column 5 is an automatic spacer.
module active(
    input  logic       rst,
    input  logic       clk,
    input  logic       next_line,
    input  logic [1:0] page,
    input  logic [6:0] x_pos,
    input  logic [7:0] display_byte,
    input  logic       pix_en,       // spi_top completed one byte

    output logic [7:0] o_data,       // spi_top.pixel_data
    output logic [1:0] y_pos,
    output logic       c_d,          // spi_top.pixel_dc
    output logic       pixel_start,
    output logic [2:0] column,
    output logic       busy
);
    typedef enum logic [1:0] {idle, command_pos, draw} state_t;
    state_t state;
    logic [2:0] counter;
    logic [6:0] first_col;

    assign column      = c_d ? counter : 3'd0;
    assign busy        = state != idle;
    assign pixel_start = busy;
    assign c_d = state == draw;

    // SPI loads the next byte on the clock after pix_en and shifts it MSB first.
    always_comb begin
        o_data = 8'h00;
        case (state)
            command_pos: case (counter)
                0: o_data = 8'h21;
                1: o_data = {1'b0, first_col};
                2: o_data = {1'b0, first_col} + 8'd5;
                3: o_data = 8'h22;
                4, 5: o_data = {6'b0, y_pos}; // start and end on the same page
                default: o_data = 8'h00;
            endcase
            draw: o_data = counter == 5 ? 8'h00 : display_byte;
            default: o_data = 8'h00;
        endcase
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            state <= idle;
            counter <= 0;
            first_col <= 0;
            y_pos <= 0;
        end else begin
            case (state)
                idle: if (next_line && x_pos <= 7'd122) begin
                    first_col <= x_pos;
                    y_pos <= page;
                    state <= command_pos;
                end
                command_pos: if (pix_en) begin
                    if (counter == 5) begin
                        counter <= 0;
                        state <= draw;
                    end else counter <= counter + 1'b1;
                end
                draw: if (pix_en) begin
                    if (counter == 5) begin
                        counter <= 0;
                        state <= idle;
                    end else begin
                        counter <= counter + 1'b1;
                    end
                end
                default: state <= idle;
            endcase
        end
    end
endmodule
