`timescale 1ns / 1ps

module Button_Input #(
    parameter integer DEBOUNCE_CYCLES = 1_000_000
) (
    input  logic       CLK,
    input  logic       BTNC,
    input  logic       BTNL,
    input  logic       BTNU,
    input  logic       BTNR,
    input  logic       BTND,
    output logic       START_RESET = 1'b0,
    output logic       PRESS_VALID = 1'b0,
    output logic [1:0] PLAYER_CODE = 2'b00
);
    localparam integer COUNT_WIDTH = (DEBOUNCE_CYCLES > 1) ? $clog2(DEBOUNCE_CYCLES) : 1;

    wire [4:0] raw_buttons = {BTNC, BTND, BTNR, BTNU, BTNL};
    (* ASYNC_REG = "TRUE" *) logic [4:0] sync_meta = '0;
    (* ASYNC_REG = "TRUE" *) logic [4:0] sync_buttons = '0;
    logic [4:0] debounced = '0;
    logic center_previous = 1'b0;
    logic direction_armed = 1'b1;

    always_ff @(posedge CLK) begin
        sync_meta    <= raw_buttons;
        sync_buttons <= sync_meta;
    end

    generate
        for (genvar i = 0; i < 5; i = i + 1) begin : debounce_button
            logic [COUNT_WIDTH-1:0] count = '0;
            always_ff @(posedge CLK) begin
                if (sync_buttons[i] == debounced[i]) begin
                    count <= '0;
                end else if (count == DEBOUNCE_CYCLES - 1) begin
                    debounced[i] <= sync_buttons[i];
                    count <= '0;
                end else begin
                    count <= count + 1'b1;
                end
            end
        end
    endgenerate

    always_ff @(posedge CLK) begin
        center_previous <= debounced[4];
        START_RESET <= debounced[4] && !center_previous;
        PRESS_VALID <= 1'b0;

        if (debounced[4]) begin
            direction_armed <= 1'b0;
            PLAYER_CODE <= 2'b00;
        end else if (debounced[3:0] == 4'b0000) begin
            direction_armed <= 1'b1;
        end else if (direction_armed) begin
            direction_armed <= 1'b0;

            case (debounced[3:0])
                4'b0001: begin PLAYER_CODE <= 2'b00; PRESS_VALID <= 1'b1; end
                4'b0010: begin PLAYER_CODE <= 2'b01; PRESS_VALID <= 1'b1; end
                4'b0100: begin PLAYER_CODE <= 2'b10; PRESS_VALID <= 1'b1; end
                4'b1000: begin PLAYER_CODE <= 2'b11; PRESS_VALID <= 1'b1; end
                default: PRESS_VALID <= 1'b0;
            endcase
        end
    end
endmodule
