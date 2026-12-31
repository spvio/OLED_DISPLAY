module display_controller #(
    parameter logic config_mac = 1'b1
)(
    input wire clk, rst, mode, disp_state,
    input wire capture, del, digit_done,
    input wire [7:0] disp_reg, src_pos, dst_pos,
    output wire request,
    output wire [6:0] col,
    output wire [1:0] page,
    output wire [3:0] digit,
    output logic deleting
);
    typedef enum logic [2:0] {IDLE, HIGH_START, HIGH_WAIT, LOW_START, LOW_WAIT} state_t;
    state_t state;
    logic [3:0] write_ptr, count;
    logic [7:0] data_reg;
    wire [7:0] metadata;
    wire [3:0] previous = write_ptr == 0 ? 4'd11 : write_ptr - 1'b1;
    wire [3:0] slot = del ? previous : write_ptr;
    logic accept;

    always_comb begin
        accept = 0;
        if (mode && state == IDLE) begin
            case (disp_state)
                config_mac: accept = del ? count != 0 : capture;
                default: ;
            endcase
        end
    end

    md_reg position(.clk, .rst, .capture(accept), .write_ptr(slot), .metadata);

    wire low_digit = state == LOW_START || state == LOW_WAIT;
    wire dst = metadata[3:0] >= 6;
    wire [7:0] base = dst ? dst_pos : src_pos;
    wire [3:0] offset = dst ? metadata[3:0] - 4'd6 : metadata[3:0];
    assign page = {dst, base[7]};
    assign col = base[6:0] + offset * 7'd12 + (low_digit ? 7'd6 : 7'd0);
    assign digit = low_digit ? data_reg[3:0] : data_reg[7:4];
    assign request = state == HIGH_START || state == LOW_START;

    always_ff @(posedge clk) begin
        if (rst) begin
            state <= IDLE;
            write_ptr <= 0;
            count <= 0;
            data_reg <= 0;
            deleting <= 0;
        end else case (state)
            IDLE: if (accept) begin
                deleting <= del;
                data_reg <= disp_reg;
                state <= HIGH_START;
            end
            HIGH_START: state <= HIGH_WAIT;
            HIGH_WAIT: if (digit_done) state <= LOW_START;
            LOW_START: state <= LOW_WAIT;
            LOW_WAIT: if (digit_done) begin
                if (deleting) begin
                    write_ptr <= previous;
                    count <= count - 1'b1;
                end else begin
                    write_ptr <= write_ptr == 11 ? 0 : write_ptr + 1'b1;
                    if (count < 12) count <= count + 1'b1;
                end
                deleting <= 0;
                state <= IDLE;
            end
            default: state <= IDLE;
        endcase
    end
endmodule
