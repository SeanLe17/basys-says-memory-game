`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: CPE 2301 Final
// Engineer: Sean Le
// 
// Create Date: 12/07/2026 08:17:12 PM
// Design Name: 
// Module Name: Seq_Gen
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// Generates a new 2-bit pseudo-random code whenever GAME_FSM tells it to
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module Seq_Gen (
    input  logic       CLK,
    input  logic       NEXT_ENABLE,
    output logic [1:0] NEW_CODE
);

    // Internal bit pattern. It starts at a known value when the FPGA turns on.
    logic [3:0] pattern = 4'b1011;

    // The lower two pattern bits select the next button/LED code.
    always_comb begin
        NEW_CODE = pattern[1:0];
    end

    // When the FSM requests another sequence entry, shift the pattern
    // and calculate one new bit.
    always_ff @(posedge CLK) begin
        if (NEXT_ENABLE) begin
            pattern <= {pattern[2:0], pattern[3] ^ pattern[2]};
        end
    end

endmodule