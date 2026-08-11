interface spi_if (
    input logic clk
);
    logic       reset;
    logic       btnU;
    logic       btnD;
    logic       btn_send;
    logic       start;
    logic       busy;
    logic       done;
    logic [7:0] tx_data;
    logic [7:0] rx_data;
    logic       sclk;
    logic       mosi;
    logic       miso;
    logic       ss_n;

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
        input start;
        input busy;
        input done;
        input tx_data;
        input rx_data;
        input sclk;
        input mosi;
        input ss_n;
        inout miso;
    endclocking

    clocking mon_cb @(posedge clk);
        default input #1step;
        input reset;
        input btnU;
        input btnD;
        input btn_send;
        input start;
        input busy;
        input done;
        input tx_data;
        input rx_data;
        input sclk;
        input mosi;
        input miso;
        input ss_n;
    endclocking

    modport DRV(clocking drv_cb, input clk);
    modport MON(clocking mon_cb, input clk);

endinterface
