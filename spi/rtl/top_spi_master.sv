`timescale 1ns / 1ps

module top_spi_master (
    input  logic clk,
    input  logic reset,
    input  logic btnU,
    input  logic btnD,
    input  logic btn_send,
    input  logic miso,
    output logic sclk,
    output logic mosi,
    output logic ss_n,

    output logic [3:0] seg_sel,
    output logic [6:0] seg_out
);

    logic start, cpol, cpha, busy, done;
    logic [7:0] tx_data, rx_data, clk_div;

    spi_master_controller U_SPI_MASTER_CNTL (
        .clk(clk),
        .reset(reset),
        .btnU(btnU),
        .btnD(btnD),
        .btn_send(btn_send),
        .busy(busy),
        .done(done),
        .rx_data(rx_data),
        .start(start),
        .cpol(cpol),
        .cpha(cpha),
        .tx_data(tx_data),
        .clk_div(clk_div)
    );

    spi_master U_SPI_MASTER (
        .clk(clk),
        .reset(reset),
        .start(start),
        .cpol(cpol),
        .cpha(cpha),
        .clk_div(clk_div),
        .tx_data(tx_data),
        .busy(busy),
        .rx_data(rx_data),
        .done(done),
        .sclk(sclk),
        .mosi(mosi),
        .miso(miso),
        .ss_n(ss_n)
    );

    spi_slave_controller U_SPI_MASTER_DISPLAY (
        .clk(clk),
        .reset(reset),
        .rx_data(rx_data),
        .done(1'b1),
        .seg_sel(seg_sel),
        .seg_out(seg_out)
    );

endmodule
