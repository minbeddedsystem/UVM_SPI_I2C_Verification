`timescale 1ns / 1ps

module I2C_Slave_Controller (
    input  logic       clk,
    input  logic       reset,
    input  logic [7:0] rx_data,
    input  logic       rx_valid,
    input  logic       tx_req,
    output logic [7:0] tx_data,
    output logic [3:0] seg_sel,
    output logic [6:0] seg_out
);

    logic [7:0] display_data;

    always_ff @(posedge clk or posedge reset) begin
        if (reset) display_data <= 8'h00;
        else if (rx_valid) display_data <= rx_data;
    end

    always_ff @(posedge clk or posedge reset) begin
        if (reset) tx_data <= 8'h00;
        else if (tx_req) tx_data <= display_data;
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

    // 10진수 변환
    logic [3:0] digit_ones, digit_tens;
    assign digit_ones = display_data % 10;
    assign digit_tens = (display_data / 10) % 10;

    logic [3:0] hex_digit;

    always_comb begin
        case (digit_idx)
            2'd0: hex_digit = digit_ones;
            2'd1: hex_digit = digit_tens;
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
            default: seg_out = 7'b1111111;
        endcase
    end

endmodule
