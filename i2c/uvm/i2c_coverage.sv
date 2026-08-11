class i2c_coverage extends uvm_subscriber #(i2c_seq_item);
    `uvm_component_utils(i2c_coverage)

    i2c_seq_item tr;

    covergroup i2c_cg;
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

        cp_ack: coverpoint tr.ack_ok {bins ack_ok = {1'b1}; bins ack_fail = {1'b0};}

        cp_done: coverpoint tr.done {bins done_ok = {1'b1};}

        cx_data_ack: cross cp_tx_data, cp_ack;

    endgroup

    function new(string name, uvm_component parent);
        super.new(name, parent);
        i2c_cg = new();
    endfunction

    function void write(i2c_seq_item t);
        tr = t;
        i2c_cg.sample();
    endfunction

    function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("COV", "================================================", UVM_LOW)
        `uvm_info("COV", "=========== Function Coverage 결과 =============", UVM_LOW)
        `uvm_info("COV", $sformatf("전체          : %6.2f %%", i2c_cg.get_inst_coverage()),
                  UVM_LOW)
        `uvm_info("COV", $sformatf(
                  "TX 데이터     : %6.2f %%", i2c_cg.cp_tx_data.get_inst_coverage()), UVM_LOW)
        `uvm_info("COV", $sformatf("ACK 상태      : %6.2f %%", i2c_cg.cp_ack.get_inst_coverage()),
                  UVM_LOW)
        `uvm_info("COV", $sformatf(
                  "완료 신호     : %6.2f %%", i2c_cg.cp_done.get_inst_coverage()), UVM_LOW)
        `uvm_info("COV", $sformatf(
                  "데이터×ACK    : %6.2f %%", i2c_cg.cx_data_ack.get_inst_coverage()), UVM_LOW)
        `uvm_info("COV", "================================================", UVM_LOW)
        if (i2c_cg.get_inst_coverage() < 100.0)
            `uvm_warning("COV", "커버리지 100% 미달! 추가 시나리오를 실행하세요.")
    endfunction

endclass
