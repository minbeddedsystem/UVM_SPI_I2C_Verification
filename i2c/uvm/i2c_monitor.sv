class i2c_monitor extends uvm_monitor;
    `uvm_component_utils(i2c_monitor)

    virtual i2c_if s_if;
    uvm_analysis_port #(i2c_seq_item) ap;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        ap = new("ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual i2c_if)::get(this, "", "s_if", s_if))
            `uvm_fatal(get_type_name(), "virtual interface(s_if)를 config_db에서 찾지 못함")
    endfunction

    task run_phase(uvm_phase phase);
        i2c_seq_item tr;

        @(negedge s_if.mon_cb.reset);
        repeat (2) @(s_if.mon_cb);

        forever begin
            @(posedge s_if.busy);
            tr = i2c_seq_item::type_id::create("tr");

            @(negedge s_if.busy);
            @(s_if.mon_cb);

            tr.tx_data = s_if.mon_cb.tx_latch;
            tr.ack_ok  = ~s_if.mon_cb.ack_latch;
            tr.rx_data = s_if.mon_cb.slave_rx_data;
            tr.done    = 1'b1;

            `uvm_info(get_type_name(), $sformatf("트랜잭션 감지: %s", tr.convert2string()),
                      UVM_HIGH)

            ap.write(tr);
        end
    endtask

endclass
