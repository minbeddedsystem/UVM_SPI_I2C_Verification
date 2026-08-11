class spi_seq_item extends uvm_sequence_item;
    rand bit [7:0] tx_data;
    rand bit       btn_up;
    rand bit       btn_dn;
    bit      [7:0] rx_data;
    bit            done;

    `uvm_object_utils_begin(spi_seq_item)
        `uvm_field_int(tx_data, UVM_ALL_ON)
        `uvm_field_int(btn_up, UVM_ALL_ON)
        `uvm_field_int(btn_dn, UVM_ALL_ON)
        `uvm_field_int(rx_data, UVM_ALL_ON)
        `uvm_field_int(done, UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "spi_seq_item");
        super.new(name);
    endfunction

    function string convert2string();
        return $sformatf("SEND tx_data=0x%02h rx_data=0x%02h done=%0b", tx_data, rx_data, done);
    endfunction
endclass
