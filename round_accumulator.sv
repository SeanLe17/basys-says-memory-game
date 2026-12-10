`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: Cal Poly SLO
// Engineer: Jack Flath
// 
// Create Date: 12/09/2026 05:40:20 PM
// Design Name: Basys Says Memory Game
// Module Name: Round_accumulator
// Project Name: Final Project 2301 Group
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


module round_accumulator(
    input logic clk,
    input logic clr,
    input logic round_inc, // this is our "enter" for the flip flops and it represents an increment
    output logic [4:0] round_count 
    );
    
    //planning
    // when we get round_inc = 1 we think of it as a +1 and an enter simultaneously

    always_ff@(posedge clk) begin
   
        if (clr)
            round_count <= 1'b1;
        else if (round_inc)
            round_count <= round_inc + round_count; //round_inc is always a 0 or a 1 in decimal
    end 
    //this will top out at round 16, so the fsm needs to stop at round 16. 
endmodule
