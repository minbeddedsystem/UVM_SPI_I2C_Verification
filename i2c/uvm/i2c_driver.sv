class i2c_driver extends uvm_driver #(i2c_seq_item);
    `uvm_component_utils(i2c_driver)

    virtual i2c_if s_if;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual i2c_if)::get(this, "", "s_if", s_if))
            `uvm_fatal(get_type_name(), "virtual interface(s_if)를 config_db에서 찾지 못함")
    endfunction

    task run_phase(uvm_phase phase);
        s_if.drv_cb.reset          <= 1'b1;
        s_if.drv_cb.btnU           <= 1'b0;
        s_if.drv_cb.btnD           <= 1'b0;
        s_if.drv_cb.btn_send       <= 1'b0;
        s_if.drv_cb.force_en       <= 1'b0;
        s_if.drv_cb.tx_data_force  <= 8'h00;
        s_if.drv_cb.btn_send_force <= 1'b0;

        repeat (5) @(s_if.drv_cb);
        s_if.drv_cb.reset <= 1'b0;
        repeat (5) @(s_if.drv_cb);

        forever begin
            seq_item_port.get_next_item(req);
            `uvm_info(get_type_name(), $sformatf("드라이브 시작: %s", req.convert2string()),
                      UVM_HIGH)
            drive_transaction(req);
            `uvm_info(get_type_name(), $sformatf("드라이브 완료: %s", req.convert2string()),
                      UVM_HIGH)
            seq_item_port.item_done();
        end
    endtask

    task drive_transaction(i2c_seq_item item);
        s_if.drv_cb.force_en       <= 1'b1;
        s_if.drv_cb.tx_data_force  <= item.tx_data;
        s_if.drv_cb.btn_send_force <= 1'b0;
        repeat (3) @(s_if.drv_cb);

        @(s_if.drv_cb iff !s_if.drv_cb.busy);
        s_if.drv_cb.btn_send_force <= 1'b1;
        @(s_if.drv_cb);
        s_if.drv_cb.btn_send_force <= 1'b0;

        fork
            begin : wait_complete
                @(posedge s_if.busy);
                @(negedge s_if.busy);
                @(s_if.drv_cb);
                item.ack_ok  = ~s_if.drv_cb.ack_latch;
                item.rx_data = s_if.drv_cb.slave_rx_data;
                item.done    = 1'b1;
            end
            begin : timeout
                repeat (300_000) @(s_if.drv_cb);
                `uvm_error("DRIVER", $sformatf(
                           "I2C 트랜잭션 타임아웃!! tx=0x%02h", item.tx_data))
                item.done = 1'b0;
            end
        join_any
        disable fork;

        s_if.drv_cb.force_en <= 1'b0;
        repeat (3) @(s_if.drv_cb);
    endtask

endclass
