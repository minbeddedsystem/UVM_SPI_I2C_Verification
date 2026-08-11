`timescale 1ns / 1ps

module I2C_Master_Controller #(
    parameter logic [6:0] SLAVE_ADDR = 7'h41
) (
    input  logic       clk,
    input  logic       reset,
    input  logic       btnU,
    input  logic       btnD,
    input  logic       btn_send,
    input  logic       busy,
    input  logic       done,
    input  logic       ack_out,
    input  logic [7:0] rx_data,
    output logic       cmd_start,
    output logic       cmd_write,
    output logic       cmd_read,
    output logic       cmd_stop,
    output logic [7:0] tx_data,
    output logic       ack_in,
    output logic [3:0] seg_sel,
    output logic [6:0] seg_out
);

    logic btnU_db, btnD_db, btn_send_db;

    button_debounce U_DB_UP (
        .clk(clk),
        .reset(reset),
        .btn_in(btnU),
        .btn_out(btnU_db)
    );
    button_debounce U_DB_DOWN (
        .clk(clk),
        .reset(reset),
        .btn_in(btnD),
        .btn_out(btnD_db)
    );
    button_debounce U_DB_SEND (
        .clk(clk),
        .reset(reset),
        .btn_in(btn_send),
        .btn_out(btn_send_db)
    );

    logic [7:0] counter;

    always_ff @(posedge clk or posedge reset) begin
        if (reset) counter <= 8'h00;
        else if (btnU_db) counter <= counter + 1;
        else if (btnD_db) counter <= counter - 1;
    end

    typedef enum logic [2:0] {
        SEQ_IDLE  = 3'd0,
        SEQ_START = 3'd1,
        SEQ_ADDR  = 3'd2,
        SEQ_DATA  = 3'd3,
        SEQ_STOP  = 3'd4
    } seq_state_e;

    seq_state_e seq_state;
    localparam logic [7:0] ADDR_WRITE = {SLAVE_ADDR, 1'b0};
    logic [7:0] tx_latch;

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            seq_state <= SEQ_IDLE;
            cmd_start <= 1'b0;
            cmd_write <= 1'b0;
            cmd_read  <= 1'b0;
            cmd_stop  <= 1'b0;
            tx_data   <= 8'h00;
            tx_latch  <= 8'h00;
            ack_in    <= 1'b1;
        end else begin
            cmd_start <= 1'b0;
            cmd_write <= 1'b0;
            cmd_read  <= 1'b0;
            cmd_stop  <= 1'b0;

            case (seq_state)
                SEQ_IDLE: begin
                    if (btn_send_db && !busy) begin
                        tx_latch  <= counter;
                        cmd_start <= 1'b1;
                        seq_state <= SEQ_START;
                    end
                end
                SEQ_START: begin
                    if (done) begin
                        cmd_write <= 1'b1;
                        tx_data   <= ADDR_WRITE;
                        seq_state <= SEQ_ADDR;
                    end
                end
                SEQ_ADDR: begin
                    if (done) begin
                        cmd_write <= 1'b1;
                        tx_data   <= tx_latch;
                        seq_state <= SEQ_DATA;
                    end
                end
                SEQ_DATA: begin
                    if (done) begin
                        cmd_stop  <= 1'b1;
                        seq_state <= SEQ_STOP;
                    end
                end
                SEQ_STOP: begin
                    if (done) seq_state <= SEQ_IDLE;
                end
                default: seq_state <= SEQ_IDLE;
            endcase
        end
    end

    logic [7:0] display_data;
    logic       ack_latch;

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            display_data <= 8'h00;
            ack_latch    <= 1'b0;
        end else if (seq_state == SEQ_DATA && done) begin
            display_data <= tx_latch;
            ack_latch    <= ack_out;
        end
    end

    logic [16:0] mux_cnt;
    logic [ 1:0] digit_idx;

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            mux_cnt   <= 0;
            digit_idx <= 0;
        end else begin
            if (mux_cnt == 17'd99_999) begin
                mux_cnt   <= 0;
                digit_idx <= digit_idx + 1;
            end else begin
                mux_cnt <= mux_cnt + 1;
            end
        end
    end

    // 10진수 변환 (0~99 표시)
    logic [3:0] digit_ones, digit_tens;
    assign digit_ones = display_data % 10;
    assign digit_tens = (display_data / 10) % 10;

    logic [3:0] hex_digit;

    always_comb begin
        case (digit_idx)
            2'd0: hex_digit = digit_ones;  // 1의 자리
            2'd1: hex_digit = digit_tens;  // 10의 자리
            2'd2: hex_digit = ack_latch ? 4'hF : 4'h0;  // ACK 상태
            2'd3: hex_digit = 4'h0;
            default: hex_digit = 4'h0;
        endcase
    end

    always_comb begin
        case (digit_idx)
            2'd0: seg_sel = 4'b1110;
            2'd1: seg_sel = 4'b1101;
            2'd2: seg_sel = 4'b1011;
            2'd3: seg_sel = 4'b0111;
            default: seg_sel = 4'b1111;
        endcase
    end

    always_comb begin
        case (hex_digit)
            4'h0: seg_out = 7'b0000001;
            4'h1: seg_out = 7'b1001111;
            4'h2: seg_out = 7'b0010010;
            4'h3: seg_out = 7'b0000110;
            4'h4: seg_out = 7'b1001100;
            4'h5: seg_out = 7'b0100100;
            4'h6: seg_out = 7'b0100000;
            4'h7: seg_out = 7'b0001111;
            4'h8: seg_out = 7'b0000000;
            4'h9: seg_out = 7'b0000100;
            4'hF: seg_out = 7'b0111000;  // ACK 상태용
            default: seg_out = 7'b1111111;
        endcase
    end

endmodule
