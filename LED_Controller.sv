`timescale 1ns / 1ps

module LED_Controller (
    input  logic       LED_ENABLE,
    input  logic [1:0] EXPECTED_CODE,
    input  logic       LOSS,
    input  logic       VICTORY_ENABLE,
    input  logic [3:0] VICTORY_PATTERN,
    input  logic       TICK,
    output logic [3:0] LED
);

    always_comb begin
        LED = 4'b0000;
        if (LOSS)
            LED = 4'b1111;
        else if (VICTORY_ENABLE)
            LED = VICTORY_PATTERN;
        else if (LED_ENABLE)
            LED = 4'b0001 << EXPECTED_CODE;
    end
endmodule
