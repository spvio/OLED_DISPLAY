// Hold the switches stable around the debounced button press.
module ioreg #(
    parameter integer DEBOUNCE_CYCLES = 1_000_000 // 10 ms at 100 MHz
)(
    input  logic clk, rst,
    input  logic [7:0] sw,
    input  logic btn,
    output logic [7:0] io_reg,
    output logic capture
);
    (* ASYNC_REG = "TRUE" *) logic [1:0] btn_sync;
    (* ASYNC_REG = "TRUE" *) logic [7:0] sw_meta, sw_sync;
    logic pressed;
    localparam integer WIDTH = DEBOUNCE_CYCLES > 1 ? $clog2(DEBOUNCE_CYCLES) : 1;
    logic [WIDTH-1:0] count;

    always_ff @(posedge clk) begin
        btn_sync <= {btn_sync[0], btn};
        sw_meta <= sw;
        sw_sync <= sw_meta;
        capture <= 0;
        if (rst) begin
            count <= 0;
            pressed <= 0;
            io_reg <= 0;
        end else if (btn_sync[1] == pressed) begin
            count <= 0;
        end else if (count == DEBOUNCE_CYCLES - 1) begin
            pressed <= btn_sync[1];
            count <= 0;
            if (btn_sync[1]) begin
                io_reg <= sw_sync;
                capture <= 1;
            end
        end else count <= count + 1'b1;
    end
endmodule
