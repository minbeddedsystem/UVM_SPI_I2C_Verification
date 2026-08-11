`timescale 1ns / 1ps

interface i2c_if (
    input logic clk
);

    logic       reset;
    logic       btnU;
    logic       btnD;
    logic       btn_send;

    logic       busy;
    logic       ack_latch;
    logic [7:0] tx_latch;

    logic [7:0] slave_rx_data;
    logic       slave_rx_valid;

    logic       force_en;
    logic [7:0] tx_data_force;
    logic       btn_send_force;

    clocking drv_cb @(posedge clk);
        default input #1step output #0;
        output reset;
        output btnU;
        output btnD;
        output btn_send;
        output force_en;
        output tx_data_force;
        output btn_send_force;
        input busy;
        input ack_latch;
        input tx_latch;
        input slave_rx_data;
        input slave_rx_valid;
    endclocking

    clocking mon_cb @(posedge clk);
        default input #1step;
        input reset;
        input busy;
        input ack_latch;
        input tx_latch;
        input slave_rx_data;
        input slave_rx_valid;
    endclocking

    modport DRV(clocking drv_cb, input clk);
    modport MON(clocking mon_cb, input clk);

endinterface
