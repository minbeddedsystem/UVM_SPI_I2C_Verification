`timescale 1ns / 1ps
`include "uvm_macros.svh"
import uvm_pkg::*;
import i2c_pkg::*;

module tb_top_i2c;

    parameter logic [6:0] SLAVE_MY_ADDR = 7'h41;

    logic clk;
    initial clk = 0;
    always #5 clk = ~clk;

    i2c_if s_if (.clk(clk));

    wire sda;
    pullup (sda);
    logic scl;

    logic [3:0] seg_sel_m, seg_sel_s;
    logic [6:0] seg_out_m, seg_out_s;

    top_i2c_master #(
        .SLAVE_ADDR(7'h41)
    ) dut (
        .clk     (clk),
        .reset   (s_if.reset),
        .btnU    (s_if.btnU),
        .btnD    (s_if.btnD),
        .btn_send(s_if.btn_send),
        .scl     (scl),
        .sda     (sda),
        .seg_sel (seg_sel_m),
        .seg_out (seg_out_m)
    );

    top_i2c_slave #(
        .MY_ADDR(SLAVE_MY_ADDR)
    ) u_slave (
        .clk    (clk),
        .reset  (s_if.reset),
        .scl    (scl),
        .sda    (sda),
        .seg_sel(seg_sel_s),
        .seg_out(seg_out_s)
    );

    assign s_if.busy           = dut.U_I2C_MASTER.busy;
    assign s_if.ack_latch      = dut.U_I2C_MASTER_CNTL.ack_latch;
    assign s_if.tx_latch       = dut.U_I2C_MASTER_CNTL.tx_latch;
    assign s_if.slave_rx_data  = u_slave.rx_data;
    assign s_if.slave_rx_valid = u_slave.rx_valid;

    always @(*) begin
        if (s_if.force_en) begin
            force dut.U_I2C_MASTER_CNTL.counter = s_if.tx_data_force;
            force dut.U_I2C_MASTER_CNTL.btn_send_db = s_if.btn_send_force;
        end else begin
            release dut.U_I2C_MASTER_CNTL.counter;
            release dut.U_I2C_MASTER_CNTL.btn_send_db;
        end
    end

    initial begin
        uvm_config_db#(virtual i2c_if)::set(null, "*", "s_if", s_if);
        run_test("i2c_random_test");
    end

    initial begin
        $fsdbDumpfile("i2c_tb.fsdb");
        $fsdbDumpvars(0, tb_top_i2c);
        $fsdbDumpSVA;
    end

endmodule
