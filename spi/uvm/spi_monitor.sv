class spi_monitor extends uvm_monitor;
    `uvm_component_utils(spi_monitor)

    virtual spi_if s_if;

    uvm_analysis_port #(spi_seq_item) ap;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        ap = new("ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual spi_if)::get(this, "", "s_if", s_if))
            `uvm_fatal(get_type_name(), "virtual interface(s_if)를 config_db에서 찾지 못함.")
    endfunction

    task run_phase(uvm_phase phase);
        spi_seq_item tr;

        @(negedge s_if.mon_cb.reset);
        @(s_if.mon_cb);

        forever begin
            @(negedge s_if.ss_n);

            tr         = spi_seq_item::type_id::create("tr");
            tr.tx_data = s_if.mon_cb.tx_data;

            @(posedge s_if.mon_cb.done);
            tr.rx_data = s_if.mon_cb.rx_data;
            tr.done    = 1'b1;

            `uvm_info(get_type_name(), $sformatf("%s", tr.convert2string()), UVM_HIGH)
            ap.write(tr);
        end
    endtask
endclass
