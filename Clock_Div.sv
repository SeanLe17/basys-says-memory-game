`timescale 1ns / 1ps

module Clock_Div #(
    parameter integer TICK_CYCLES = 50_000_000
) (
    input  logic CLK,
    output logic TICK = 1'b0
);
    localparam integer COUNT_WIDTH = (TICK_CYCLES > 1) ? $clog2(TICK_CYCLES) : 1;
    logic [COUNT_WIDTH-1:0] count = '0;

    always_ff @(posedge CLK) begin
        TICK <= 1'b0;
        if (count == TICK_CYCLES - 1) begin
            count <= '0;
            TICK  <= 1'b1;
        end else begin
            count <= count + 1'b1;
        end
    end
endmodule
