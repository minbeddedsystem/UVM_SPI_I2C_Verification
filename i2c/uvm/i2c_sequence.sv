class i2c_base_seq extends uvm_sequence #(i2c_seq_item);
    `uvm_object_utils(i2c_base_seq)

    function new(string name = "i2c_base_seq");
        super.new(name);
    endfunction

    // 지정된 데이터를 한 번 전송
    task do_send(bit [7:0] data);
        i2c_seq_item item;
        item = i2c_seq_item::type_id::create("item");
        start_item(item);
        item.tx_data = data;
        finish_item(item);
    endtask

endclass

// random test
class i2c_random_seq extends i2c_base_seq;
    `uvm_object_utils(i2c_random_seq)

    int num = 1000;

    function new(string name = "i2c_random_seq");
        super.new(name);
    endfunction

    task body();
        `uvm_info(get_type_name(), $sformatf("랜덤 시나리오 시작 (%0d 반복)", num),
                  UVM_LOW)
        repeat (num) begin
            i2c_seq_item item;
            item = i2c_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize()) `uvm_error("SEQ", "randomize 실패")
            finish_item(item);
        end
        `uvm_info(get_type_name(), "랜덤 시나리오 종료", UVM_LOW)
    endtask

endclass

// corner case test
class i2c_corner_seq extends i2c_base_seq;
    `uvm_object_utils(i2c_corner_seq)

    function new(string name = "i2c_corner_seq");
        super.new(name);
    endfunction

    task body();
        bit [7:0] corners[] = '{8'h00, 8'hFF, 8'hAA, 8'h55, 8'h01, 8'hFE};
        `uvm_info(get_type_name(), "코너 케이스 시나리오 시작", UVM_LOW)
        foreach (corners[i]) begin
            do_send(corners[i]);
        end
        `uvm_info(get_type_name(), "코너 케이스 시나리오 종료", UVM_LOW)
    endtask

endclass

// 순차 증가 test
class i2c_incr_seq extends i2c_base_seq;
    `uvm_object_utils(i2c_incr_seq)

    int num = 256;

    function new(string name = "i2c_incr_seq");
        super.new(name);
    endfunction

    task body();
        `uvm_info(get_type_name(),
                  $sformatf("순차 증가 시나리오 시작 (%0d 반복)", num), UVM_LOW)
        for (int i = 0; i < num; i++) begin
            do_send(8'(i));
        end
        `uvm_info(get_type_name(), "순차 증가 시나리오 종료", UVM_LOW)
    endtask

endclass

// NACK test
class i2c_nack_seq extends i2c_base_seq;
    `uvm_object_utils(i2c_nack_seq)

    function new(string name = "i2c_nack_seq");
        super.new(name);
    endfunction

    task body();
        i2c_seq_item item;
        bit [7:0] data_vals[] = '{8'h00, 8'hFF, 8'hAA, 8'h55, 8'h01, 8'h80, 8'hFE};

        `uvm_info(get_type_name(),
                  "NACK 시나리오 시작 (slave 주소 불일치, 7종 데이터)", UVM_LOW)

        foreach (data_vals[i]) begin
            item = i2c_seq_item::type_id::create("item");
            start_item(item);
            item.tx_data     = data_vals[i];
            item.expect_nack = 1'b1;
            finish_item(item);
        end

        `uvm_info(get_type_name(), "NACK 시나리오 종료", UVM_LOW)
    endtask

endclass
