class i2c_seq_item extends uvm_sequence_item;

    rand bit [7:0] tx_data;

    bit      [7:0] rx_data;
    bit            ack_ok;
    bit            done;
    bit            expect_nack;

    `uvm_object_utils_begin(i2c_seq_item)
        `uvm_field_int(tx_data, UVM_ALL_ON)
        `uvm_field_int(rx_data, UVM_ALL_ON)
        `uvm_field_int(ack_ok, UVM_ALL_ON)
        `uvm_field_int(done, UVM_ALL_ON)
        `uvm_field_int(expect_nack, UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "i2c_seq_item");
        super.new(name);
    endfunction

    function string convert2string();
        return $sformatf(
            "tx=0x%02h rx=0x%02h ack_ok=%0b done=%0b expect_nack=%0b",
            tx_data,
            rx_data,
            ack_ok,
            done,
            expect_nack
        );
    endfunction

endclass
