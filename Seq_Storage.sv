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
    input  logic       CLK,
    input  logic       WRITE_ENABLE,
    input  logic [3:0] WRITE_ADDR,
    input  logic [1:0] NEW_CODE,
    input  logic [3:0] READ_ADDR,
    output logic [1:0] EXPECTED_CODE
);

    // Sixteen storage locations. Each location holds one 2-bit code.
    logic [1:0] memory [0:15];

    // Save NEW_CODE into the selected storage location.
    always_ff @(posedge CLK) begin
        if (WRITE_ENABLE) begin
            memory[WRITE_ADDR] <= NEW_CODE;
        end
    end

    // Send out the code stored at the selected read address.
    always_comb begin
        EXPECTED_CODE = memory[READ_ADDR];
    end

endmodule