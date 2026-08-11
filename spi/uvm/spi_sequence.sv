class spi_base_seq extends uvm_sequence #(spi_seq_item);
    `uvm_object_utils(spi_base_seq)

    function new(string name = "spi_base_seq");
        super.new(name);
    endfunction

    task do_send(bit [7:0] data);
        spi_seq_item item;
        item = spi_seq_item::type_id::create("item");
        start_item(item);
        item.tx_data = data;
        finish_item(item);
    endtask
endclass

class spi_wr_rd_seq extends spi_base_seq;
    `uvm_object_utils(spi_wr_rd_seq)

    rand int num;
    constraint c_num {num inside {[5 : 20]};}

    function new(string name = "spi_wr_rd_seq");
        super.new(name);
    endfunction

    task body();
        bit [7:0] data_q[$];
        bit [7:0] data;

        `uvm_info(get_type_name(), $sformatf("wr_rd 시나리오 시작 (%0d 반복)", num),
                  UVM_LOW)

        repeat (num) begin
            data = $urandom_range(0, 255);
            data_q.push_back(data);
            do_send(data);
        end

        `uvm_info(get_type_name(), "wr_rd 시나리오 종료.", UVM_LOW)
    endtask
endclass

// random test
class spi_random_seq extends spi_base_seq;
    `uvm_object_utils(spi_random_seq)

    rand int num;
    constraint c_num {num inside {[10 : 50]};}

    function new(string name = "spi_random_seq");
        super.new(name);
    endfunction

    task body();
        spi_seq_item item;

        `uvm_info(get_type_name(), $sformatf("random 시나리오 시작 (%0d 반복)", num),
                  UVM_LOW)

        repeat (num) begin
            item = spi_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {tx_data inside {[8'h00 : 8'hFF]};})
                `uvm_error("SEQ", "randomize 실패")
            finish_item(item);
        end

        `uvm_info(get_type_name(), "random 시나리오 종료.", UVM_LOW)
    endtask
endclass

// corner case test
class spi_corner_seq extends spi_base_seq;
    `uvm_object_utils(spi_corner_seq)

    function new(string name = "spi_corner_seq");
        super.new(name);
    endfunction

    task body();
        bit [7:0] corners[] = '{8'h00, 8'hFF, 8'hAA, 8'h55, 8'h01, 8'hFE};

        `uvm_info(get_type_name(), "corner 시나리오 시작", UVM_LOW)

        foreach (corners[i]) begin
            do_send(corners[i]);
        end

        `uvm_info(get_type_name(), "corner 시나리오 종료.", UVM_LOW)
    endtask
endclass
