class i2c_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(i2c_scoreboard)

    uvm_analysis_imp #(i2c_seq_item, i2c_scoreboard) imp;

    int send_count = 0;
    int pass_count = 0;
    int fail_count = 0;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        imp = new("imp", this);
    endfunction

    function void write(i2c_seq_item tr);
        // config_db로 test에서 설정한 expect_nack 읽기
        // trouble shooting에 적기
        bit exp_nack = 0;
        void'(uvm_config_db#(bit)::get(this, "", "expect_nack", exp_nack));

        send_count++;

        // 완료 확인
        if (!tr.done) begin
            `uvm_error(get_type_name(), $sformatf(
                                            "FAIL [타임아웃]: 트랜잭션 미완료 - %s",
                                            tr.convert2string()))
            fail_count++;
            return;
        end

        // NACK test
        if (exp_nack) begin
            if (!tr.ack_ok) begin
                pass_count++;
                `uvm_info(get_type_name(),
                          $sformatf(
                              "PASS [NACK 정상]: 주소 불일치 → NACK 수신 확인 - %s",
                              tr.convert2string()), UVM_LOW)
            end else begin
                fail_count++;
                `uvm_error(get_type_name(), $sformatf(
                           "FAIL [NACK test인데 ACK 수신됨]: %s", tr.convert2string()))
            end
            return;
        end

        // ACK test
        if (!tr.ack_ok) begin
            `uvm_error(get_type_name(), $sformatf("FAIL [NACK]: Slave 미응답 - %s",
                                                  tr.convert2string()))
            fail_count++;
            return;
        end

        // Loopback
        if (tr.rx_data === tr.tx_data) begin
            pass_count++;
            `uvm_info(get_type_name(), $sformatf("PASS: %s", tr.convert2string()), UVM_HIGH)
        end else begin
            fail_count++;
            `uvm_error(
                get_type_name(), $sformatf(
                "FAIL [데이터 불일치]: tx=0x%02h slave_rx=0x%02h", tr.tx_data, tr.rx_data))
        end
    endfunction

    function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("SCB", "==============================================", UVM_LOW)
        `uvm_info("SCB", "=========== Scoreboard 최종 리포트 ===========", UVM_LOW)
        `uvm_info("SCB", $sformatf(" 전송 횟수  : %0d", send_count), UVM_LOW)
        `uvm_info("SCB", $sformatf(" PASS       : %0d", pass_count), UVM_LOW)
        `uvm_info("SCB", $sformatf(" FAIL       : %0d", fail_count), UVM_LOW)
        if (fail_count == 0) `uvm_info("SCB", "전체 PASS! ^_^", UVM_LOW)
        else `uvm_error("SCB", $sformatf(" ✗ %0d건 실패", fail_count))
        `uvm_info("SCB", "==============================================", UVM_LOW)
    endfunction

endclass
