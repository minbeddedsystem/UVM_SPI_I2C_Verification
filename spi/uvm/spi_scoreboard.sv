class spi_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(spi_scoreboard)

    uvm_analysis_imp #(spi_seq_item, spi_scoreboard)       imp;

    bit                                              [7:0] prev_tx;
    bit                                                    is_first   = 1;

    int                                                    send_count = 0;
    int                                                    pass_count = 0;
    int                                                    fail_count = 0;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        imp = new("imp", this);
    endfunction

    function void write(spi_seq_item tr);
        bit [7:0] expected_rx;
        send_count++;

        if (!tr.done) begin
            `uvm_error(get_type_name(), $sformatf("FAIL: done 미검출 - %s", tr.convert2string()))
            fail_count++;
            return;
        end

        if (is_first) begin
            expected_rx = 8'h00;
            is_first    = 0;
        end else begin
            expected_rx = prev_tx;
        end

        if (tr.rx_data === expected_rx) begin
            pass_count++;
            `uvm_info(get_type_name(), $sformatf("PASS: %s (기대 rx=0x%02h)",
                                                 tr.convert2string(), expected_rx), UVM_HIGH)
        end else begin
            fail_count++;
            `uvm_error(get_type_name(), $sformatf(
                       "FAIL: %s (기대 rx=0x%02h, 실제 rx=0x%02h)",
                       tr.convert2string(),
                       expected_rx,
                       tr.rx_data
                       ))
        end

        prev_tx = tr.tx_data;
    endfunction

    function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("SCB", "==============================================", UVM_LOW)
        `uvm_info("SCB", "=========== Scoreboard 최종 리포트 ===========", UVM_LOW)
        `uvm_info("SCB", $sformatf(" 전송 횟수  : %0d", send_count), UVM_LOW)
        `uvm_info("SCB", $sformatf(" pass count : %0d", pass_count), UVM_LOW)
        `uvm_info("SCB", $sformatf(" fail count : %0d", fail_count), UVM_LOW)
        `uvm_info("SCB", "==============================================", UVM_LOW)
    endfunction

endclass
