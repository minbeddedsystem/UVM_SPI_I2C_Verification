`include "uvm_macros.svh"
import uvm_pkg::*;
import spi_pkg::*;

module tb_top ();
    logic clk;

    initial clk = 0;
    always #5 clk = ~clk;

    spi_if s_if (.clk(clk));

    logic [3:0] seg_sel;
    logic [6:0] seg_out;

    logic [7:0] slave_rx_data;
    logic       slave_done;

    top_spi_master dut (
        .clk     (s_if.clk),
        .reset   (s_if.reset),
        .btnU    (s_if.btnU),
        .btnD    (s_if.btnD),
        .btn_send(s_if.btn_send),
        .miso    (s_if.miso),
        .sclk    (s_if.sclk),
        .mosi    (s_if.mosi),
        .ss_n    (s_if.ss_n),
        .seg_sel (seg_sel),
        .seg_out (seg_out)
    );

    spi_slave u_slave (
        .clk    (clk),
        .reset  (s_if.reset),
        .tx_data(slave_rx_data),
        .rx_data(slave_rx_data),
        .done   (slave_done),
        .sclk   (s_if.sclk),
        .mosi   (s_if.mosi),
        .miso   (s_if.miso),
        .ss_n   (s_if.ss_n)
    );

    assign s_if.start   = dut.U_SPI_MASTER_CNTL.start;
    assign s_if.busy    = dut.U_SPI_MASTER.busy;
    assign s_if.done    = dut.U_SPI_MASTER.done;
    assign s_if.tx_data = dut.U_SPI_MASTER_CNTL.tx_data;
    assign s_if.rx_data = dut.U_SPI_MASTER.rx_data;


    always @(*) begin
        if (s_if.force_en) begin
            force dut.U_SPI_MASTER_CNTL.counter = s_if.tx_data_force;
            force dut.U_SPI_MASTER_CNTL.btn_send_debounce = s_if.btn_send_force;
        end else begin
            release dut.U_SPI_MASTER_CNTL.counter;
            release dut.U_SPI_MASTER_CNTL.btn_send_debounce;
        end
    end

    initial begin
        uvm_config_db#(virtual spi_if)::set(null, "*", "s_if", s_if);
        run_test("spi_random_test");
    end

    initial begin
        $fsdbDumpfile("spi_tb.fsdb");
        $fsdbDumpvars(0);
    end

endmodule
