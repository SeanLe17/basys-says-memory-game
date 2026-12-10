`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: Cal Poly SLO
// Engineer: Jack Flath
// 
// Create Date: 12/09/2026 07:02:58 PM
// Design Name: Basys Say Memory Game
// Module Name: game_fsm
// Project Name: Final Project 2301
// Target Devices: BASYS 3
// Tool Versions: 2025.2
// Description: FSM that controls the flow of the game. Depending on user input, this sets various signals high/low 
// for other modules to use that control the game behavior. 
// Additional Comments: have fun!
//////////////////////////////////////////////////////////////////////////////////


module game_fsm(
    input logic clk, tick, start_reset, press_valid, correct, clr,
    input logic [4:0] round_count,
    output logic next_enable, write_enable, round_inc, round_rst, led_enable, loss, victory_enable,
    output logic [3:0] write_addr, read_addr
    );
    
    typedef enum logic [3:0] {
        IDLE        = 4'b0000,
        INIT        = 4'b0001,
        START_ROUND = 4'b0010,
        GEN         = 4'b0011,
        SAVE        = 4'b0100,
        SHOW_ON     = 4'b0101,
        SHOW_OFF    = 4'b0110,
        INPUT_WAIT  = 4'b0111,
        INPUT_CHECK = 4'b1000,
        ADVANCE     = 4'b1001,
        LOSE        = 4'b1010,
        WIN         = 4'b1011
    } STATES;
    
    STATES PS, NS; //Present State, Next State

    //internal signals
    logic [3:0] sequence_index; // current value of the sequence index
    logic [3:0] next_index; // next value of the sequence index
    logic correct_next; // next value of the comparison result
    logic correct_seq; // remembers the comparison when a valid press is received
    
    always_ff @ (posedge clk or posedge clr) begin
        if (clr == 1'b1) begin
            PS <= IDLE;
            sequence_index <= 4'b0000;
            correct_seq <= 1'b0; // clear the saved comparison
        end
        else begin
            PS <= NS;
            sequence_index <= next_index;
            correct_seq <= correct_next;
        end
    end

    /////////// states :3
    always_comb begin
        
        // defaults
        NS = PS;
        next_index = sequence_index;
        correct_next = correct_seq;
        write_addr = 4'b0000;
        read_addr = sequence_index;
        // remember to set these signals to LOW or else everything breaks!!
        next_enable = 1'b0;
        write_enable = 1'b0;
        round_inc = 1'b0;
        round_rst = 1'b0;
        led_enable = 1'b0;
        loss = 1'b0;
        victory_enable = 1'b0;

        case (PS)

            // idle state
            IDLE: begin
                // wait for start_reset below
            end  
            
            // initialize new game
            INIT: begin
                round_rst = 1'b1;
                next_index = 4'b0000;
                correct_next = 1'b0;

                NS = START_ROUND;
            end

            // change round count from 0 to 1
            START_ROUND: begin
                round_inc = 1'b1;

                NS = GEN;
            end

            // generate new sequence entry
            GEN: begin
                next_enable = 1'b1;

                NS = SAVE;
            end

            // save generated entry
            SAVE: begin
                write_enable = 1'b1;

                // round 1 writes address 0,
                // round 2 writes address 1, and so on...
                write_addr = round_count[3:0] - 4'd1;

                // show the first sequence value at the first index
                next_index = 4'b0000;

                NS = SHOW_ON;
            end

            // flash the current entry for the user to memorize
            SHOW_ON: begin
                led_enable = 1'b1;

                if (tick == 1'b1)
                    NS = SHOW_OFF;
            end

            // turn off LED between entries so that this becomes a memory game
            SHOW_OFF: begin
                led_enable = 1'b0;

                if (tick == 1'b1) begin

                    // check if final sequence bit was shown
                    if (sequence_index == (round_count[3:0] - 4'd1)) begin
                        next_index = 4'b0000;
                        NS = INPUT_WAIT;
                    end
                    else begin
                        next_index = sequence_index + 4'd1;
                        NS = SHOW_ON;
                    end
                end
            end

            // wait for input
            INPUT_WAIT: begin

                if (press_valid == 1'b1) begin
                    // check if press is valid, if valid > move to saving the value. 
                    correct_next = correct;
                    NS = INPUT_CHECK;
                end
            end

            // compare inputs. wrong input = loss. sequence of successful inputs = win. 
            INPUT_CHECK: begin

                if (correct_seq == 1'b0) begin
                    NS = LOSE;
                end
                else if (sequence_index == (round_count[3:0] - 4'd1)) begin

                    // fsm transitions to win state if all 16 rounds are completed
                    if (round_count == 5'b10000)
                        NS = WIN;
                    else
                        NS = ADVANCE;
                end
                else begin
                    // More entries remain to be checked
                    next_index = sequence_index + 4'd1;
                    NS = INPUT_WAIT;
                end
            end

            // advance to the next round
            ADVANCE: begin
                round_inc = 1'b1;
                next_index = 4'b0000;

                NS = GEN;
            end

            // loss state
            LOSE: begin
                loss = 1'b1;

                // loss signal is held high until the user presses reset. this is reset when the always_comb block runs again.
            end

            // win state! congrats! <3
            WIN: begin
                victory_enable = 1'b1;

                // victory signal is held high until the user presses reset. this is reset when the always_comb block runs again.
            end

            default: begin
                NS = IDLE;
            end

        endcase

        // start or restart the game from any state
        if (start_reset == 1'b1)
            NS = INIT;

    end

endmodule