`timescale 1ns / 1ps

module top_i2c_master #(
    parameter logic [6:0] SLAVE_ADDR = 7'h41
) (
    input  logic       clk,
    input  logic       reset,
    input  logic       btnU,
    input  logic       btnD,
    input  logic       btn_send,
    output logic       scl,
    inout  wire        sda,
    output logic [3:0] seg_sel,
    output logic [6:0] seg_out
);

    logic cmd_start, cmd_write, cmd_read, cmd_stop;
    logic [7:0] tx_data;
    logic [7:0] rx_data;
    logic       ack_in;
    logic       ack_out;
    logic       busy;
    logic       done;


    I2C_Master_top U_I2C_MASTER (
        .clk      (clk),
        .reset    (reset),
        .cmd_start(cmd_start),
        .cmd_write(cmd_write),
        .cmd_read (cmd_read),
        .cmd_stop (cmd_stop),
        .tx_data  (tx_data),
        .rx_data  (rx_data),
        .ack_in   (ack_in),
        .ack_out  (ack_out),
        .busy     (busy),
        .done     (done),
        .scl      (scl),
        .sda      (sda)
    );


    I2C_Master_Controller #(
        .SLAVE_ADDR(SLAVE_ADDR)
    ) U_I2C_MASTER_CNTL (
        .clk      (clk),
        .reset    (reset),
        .btnU     (btnU),
        .btnD     (btnD),
        .btn_send (btn_send),
        .busy     (busy),
        .done     (done),
        .ack_out  (ack_out),
        .rx_data  (rx_data),
        .cmd_start(cmd_start),
        .cmd_write(cmd_write),
        .cmd_read (cmd_read),
        .cmd_stop (cmd_stop),
        .tx_data  (tx_data),
        .ack_in   (ack_in),
        .seg_sel  (seg_sel),
        .seg_out  (seg_out)
    );

endmodule
