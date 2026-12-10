`timescale 1ns / 1ps

module Victory_Sequence (
    input  logic       CLK,
    input  logic       TICK,
    input  logic       VICTORY_ENABLE,
    output logic [3:0] VICTORY_PATTERN = 4'b1111
);
    always_ff @(posedge CLK) begin
        if (!VICTORY_ENABLE)
            VICTORY_PATTERN <= 4'b1111;
        else if (TICK)
            VICTORY_PATTERN <= ~VICTORY_PATTERN;
    end
endmodule
