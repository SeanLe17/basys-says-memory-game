`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: Cal Poly SLO
// Engineer: Jack Flath
// 
// Create Date: 12/09/2026 06:42:57 PM
// Design Name: Basys Says Memory Game
// Module Name: input_check
// Project Name: Final Project 2301
// Target Devices: 
// Tool Versions: 2025.2
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module input_check(
    // compare expected result to received result
    // compare as the bits come in
    // if player_code equals expected_code, set correct equal to 1 
    // if they do not match, correct = 0 and then round resets
    input logic [2:0] expected,
    input logic [2:0] player,
    output logic correct
    );
    
    initial begin
    
        if (expected == player)
            correct <= 1'b1;
        else if (expected != player)
            correct <= 1'b0;
       
    end
    
endmodule
