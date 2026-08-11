class spi_coverage extends uvm_subscriber #(spi_seq_item);
    `uvm_component_utils(spi_coverage)

    spi_seq_item tr;

    covergroup spi_cg;
        option.per_instance = 1;

        cp_tx_data: coverpoint tr.tx_data {
            bins data_zero = {8'h00};
            bins data_max = {8'hFF};
            bins data_alt_a = {8'hAA};
            bins data_alt_5 = {8'h55};
            bins data_low = {[8'h01 : 8'h3F]};
            bins data_mid = {[8'h40 : 8'hBF]};
            bins data_high = {[8'hC0 : 8'hFE]};
        }

        cp_rx_data: coverpoint tr.rx_data {bins rx_zero = {8'h00}; bins rx_etc = {[8'h01 : 8'hFF]};}

        cp_done: coverpoint tr.done {bins done_ok = {1'b1};}

        cx_tx_done: cross cp_tx_data, cp_done;

    endgroup

    function new(string name, uvm_component parent);
        super.new(name, parent);
        spi_cg = new();
    endfunction

    function void write(spi_seq_item t);
        tr = t;
        spi_cg.sample();
    endfunction

    function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("COV", "================================================", UVM_LOW)
        `uvm_info("COV", "=========== Function Coverage 결과 =============", UVM_LOW)
        `uvm_info("COV", $sformatf("전체          : %6.2f %%", spi_cg.get_inst_coverage()),
                  UVM_LOW)
        `uvm_info("COV", $sformatf(
                  "TX 데이터     : %6.2f %%", spi_cg.cp_tx_data.get_inst_coverage()), UVM_LOW)
        `uvm_info("COV", $sformatf(
                  "RX 데이터     : %6.2f %%", spi_cg.cp_rx_data.get_inst_coverage()), UVM_LOW)
        `uvm_info("COV", $sformatf("done 신호     : %6.2f %%", spi_cg.cp_done.get_inst_coverage()
                  ), UVM_LOW)
        `uvm_info("COV", $sformatf(
                  "TX × done     : %6.2f %%", spi_cg.cx_tx_done.get_inst_coverage()), UVM_LOW)
        `uvm_info("COV", "================================================", UVM_LOW)

        if (spi_cg.get_inst_coverage() < 100.0) begin
            `uvm_warning(
                "COV",
                "커버리지 100% 미달! 시나리오를 추가하거나 테스트를 더 진행하세요.")
        end
    endfunction
endclass
