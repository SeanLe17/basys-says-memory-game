`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: CPE 2301 Final
// Engineer: Sean Le
// 
// Create Date: 12/08/2026 02:09:35 PM
// Design Name: 
// Module Name: Seq_Gen
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
//Connects all game modules to the Basys3 buttons, LEDs, and display.
// 
// Dependencies: 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////
module Game_Top (
    input logic CLK,
    input logic BTNC,
    input logic BTNL,
    input logic BTNU,
    input logic BTNR,
    input logic BTND,

    output logic [3:0] LED,
    output logic [7:0] ssegs,
    output logic [3:0] disp_en
);

    logic tick;
    logic start_reset;
    logic press_valid;
    logic [1:0] player_code;

    logic next_enable;
    logic [1:0] new_code;
    logic write_enable;
    logic [3:0] write_addr;
    logic [3:0] read_addr;
    logic [1:0] expected_code;

    logic correct;
    logic round_inc;
    logic round_rst;
    logic [4:0] round_count;

    logic led_enable;
    logic loss;
    logic victory_enable;
    logic [3:0] victory_pattern;


    Button_Input button_input_inst (
        .CLK         (CLK),
        .BTNC        (BTNC),
        .BTNL        (BTNL),
        .BTNU        (BTNU),
        .BTNR        (BTNR),
        .BTND        (BTND),
        .START_RESET (start_reset),
        .PRESS_VALID (press_valid),
        .PLAYER_CODE (player_code)
    );

    Clock_Div clock_div_inst (
        .CLK  (CLK),
        .TICK (tick)
    );

    Seq_Gen seq_gen_inst (
        .CLK         (CLK),
        .NEXT_ENABLE (next_enable),
        .NEW_CODE    (new_code)
    );

    Seq_Storage seq_storage_inst (
        .CLK           (CLK),
        .WRITE_ENABLE  (write_enable),
        .WRITE_ADDR    (write_addr),
        .NEW_CODE      (new_code),
        .READ_ADDR     (read_addr),
        .EXPECTED_CODE (expected_code)
    );

    Input_Checker input_checker_inst (
        .PLAYER_CODE   (player_code),
        .EXPECTED_CODE (expected_code),
        .CORRECT       (correct)
    );

    Round_Accumulator round_accumulator_inst (
        .CLK         (CLK),
        .ROUND_INC   (round_inc),
        .ROUND_RST   (round_rst),
        .ROUND_COUNT (round_count)
    );

    Game_FSM game_fsm_inst (
        .CLK            (CLK),
        .TICK           (tick),
        .START_RESET    (start_reset),
        .PRESS_VALID    (press_valid),
        .CORRECT        (correct),
        .ROUND_COUNT    (round_count),
        .NEXT_ENABLE    (next_enable),
        .WRITE_ENABLE   (write_enable),
        .WRITE_ADDR     (write_addr),
        .READ_ADDR      (read_addr),
        .ROUND_INC      (round_inc),
        .ROUND_RST      (round_rst),
        .LED_ENABLE     (led_enable),
        .LOSS           (loss),
        .VICTORY_ENABLE (victory_enable)
    );

    Victory_Sequence victory_sequence_inst (
        .CLK             (CLK),
        .TICK            (tick),
        .VICTORY_ENABLE  (victory_enable),
        .VICTORY_PATTERN (victory_pattern)
    );

    LED_Controller led_controller_inst (
        .LED_ENABLE      (led_enable),
        .EXPECTED_CODE   (expected_code),
        .LOSS            (loss),
        .VICTORY_ENABLE  (victory_enable),
        .VICTORY_PATTERN (victory_pattern),
        .TICK            (tick),
        .LED             (LED)
    );

    univ_sseg seven_segment_inst (
        .cnt1    ({9'b0, round_count}),
        .cnt2    (7'b0),
        .valid   (!loss),
        .dp_en   (1'b0),
        .dp_sel  (2'b00),
        .mod_sel (2'b10),
        .sign    (1'b0),
        .clk     (CLK),
        .ssegs   (ssegs),
        .disp_en (disp_en)
    );

endmodule