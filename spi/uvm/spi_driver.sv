class spi_driver extends uvm_driver #(spi_seq_item);
    `uvm_component_utils(spi_driver)

    virtual spi_if s_if;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual spi_if)::get(this, "", "s_if", s_if))
            `uvm_fatal(get_type_name(), "virtual interface(s_if)를 config_db에서 찾지 못함.")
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
            `uvm_info("DRIVER", $sformatf("get_next_item : %s", req.convert2string()), UVM_DEBUG)
            drive_transaction(req);
            `uvm_info(get_type_name(), $sformatf("구동 완료 : %s", req.convert2string()),
                      UVM_HIGH)
            seq_item_port.item_done();
        end
    endtask

    task drive_transaction(spi_seq_item item);
        s_if.drv_cb.force_en       <= 1'b1;
        s_if.drv_cb.tx_data_force  <= item.tx_data;
        s_if.drv_cb.btn_send_force <= 1'b0;
        repeat (3) @(s_if.drv_cb);

        @(s_if.drv_cb iff !s_if.drv_cb.busy);
        s_if.drv_cb.btn_send_force <= 1'b1;
        @(s_if.drv_cb);
        s_if.drv_cb.btn_send_force <= 1'b0;

        fork
            begin : wait_done
                @(s_if.drv_cb iff s_if.drv_cb.done);
                item.rx_data = s_if.drv_cb.rx_data;
                item.done    = 1'b1;
            end
            begin : timeout
                repeat (100_000) @(s_if.drv_cb);
                `uvm_error("DRIVER", "SPI 전송 타임아웃 발생")
            end
        join_any
        disable fork;

        s_if.drv_cb.force_en <= 1'b0;
        @(s_if.drv_cb);
    endtask
endclass
