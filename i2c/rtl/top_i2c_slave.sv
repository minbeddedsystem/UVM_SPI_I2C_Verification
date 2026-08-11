`timescale 1ns / 1ps

module top_i2c_slave #(
    parameter logic [6:0] MY_ADDR = 7'h41
) (
    input  logic       clk,
    input  logic       reset,
    input  logic       scl,
    inout  wire        sda,
    output logic [3:0] seg_sel,
    output logic [6:0] seg_out
);

    logic [7:0] rx_data;
    logic       rx_valid;
    logic [7:0] tx_data;
    logic       tx_req;
    logic       busy;

    I2C_Slave_top U_I2C_SLAVE (
        .clk     (clk),
        .reset   (reset),
        .my_addr (MY_ADDR),
        .tx_data (tx_data),
        .rx_data (rx_data),
        .rx_valid(rx_valid),
        .tx_req  (tx_req),
        .busy    (busy),
        .scl     (scl),
        .sda     (sda)
    );

    I2C_Slave_Controller U_I2C_SLAVE_CNTL (
        .clk     (clk),
        .reset   (reset),
        .rx_data (rx_data),
        .rx_valid(rx_valid),
        .tx_req  (tx_req),
        .tx_data (tx_data),
        .seg_sel (seg_sel),
        .seg_out (seg_out)
    );

endmodule
