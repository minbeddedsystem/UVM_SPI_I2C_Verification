`timescale 1ns / 1ps

module spi_master_controller (
    input  logic       clk,
    input  logic       reset,
    input  logic       btnU,
    input  logic       btnD,
    input  logic       btn_send,
    input  logic       busy,
    input  logic       done,
    input  logic [7:0] rx_data,
    output logic       start,
    output logic       cpol,
    output logic       cpha,
    output logic [7:0] tx_data,
    output logic [7:0] clk_div
);

    logic btnU_debounce, btnD_debounce, btn_send_debounce;

    button_debounce U_BTN_DB_UP (
        .clk(clk),
        .reset(reset),
        .btn_in(btnU),
        .btn_out(btnU_debounce)
    );

    button_debounce U_BTN_DB_DOWN (
        .clk(clk),
        .reset(reset),
        .btn_in(btnD),
        .btn_out(btnD_debounce)
    );

    button_debounce U_BTN_DB_SEND (
        .clk(clk),
        .reset(reset),
        .btn_in(btn_send),
        .btn_out(btn_send_debounce)
    );

    // counter
    logic [7:0] counter;

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            counter <= 8'h00;
        end else begin
            if (btnU_debounce) counter <= counter + 1;
            else if (btnD_debounce) counter <= counter - 1;
        end
    end

    assign tx_data = counter;
    assign cpol = 1'b0;
    assign cpha = 1'b0;
    assign clk_div = 8'd49;

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            start <= 1'b0;
        end else begin
            start <= btn_send_debounce & ~busy;
        end
    end

endmodule
