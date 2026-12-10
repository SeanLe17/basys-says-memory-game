`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: CPE 2301 Final
// Engineer: Sean Le
// 
// Create Date: 12/08/2026 12:56:06 PM
// Design Name: 
// Module Name: Seq_Storage
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
//This module stores up to sixteen two-bit LED/button codes.
//When WRITE_ENABLE is high, it saves NEW_CODE at WRITE_ADDR; 
//READ_ADDR selects which saved code appears at EXPECTED_CODE.
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module Seq_Storage (
    input logic CLK, WRITE_ENABLE,
    input logic [3:0] WRITE_ADDR, READ_ADDR,
    input logic [1:0] NEW_CODE,
    output logic [1:0] EXPECTED_CODE
);

    // holds the 16 codes for the game sequence
    logic [1:0] saved_codes [0:15];

    // write a new code when the FSM says to
    always_ff @(posedge CLK) begin
        if (WRITE_ENABLE) begin
            saved_codes[WRITE_ADDR] <= NEW_CODE;
        end
    end

    // read whichever saved code the FSM selects
    always_comb begin
        EXPECTED_CODE = saved_codes[READ_ADDR];
    end

endmodule