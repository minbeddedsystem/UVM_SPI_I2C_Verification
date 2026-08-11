`timescale 1ns / 1ps

module spi_slave_controller (
    input  logic       clk,
    input  logic       reset,
    input  logic [7:0] rx_data,
    input  logic       done,
    output logic [3:0] seg_sel,  // 자리 선택
    output logic [6:0] seg_out   // 세그먼트 출력
);

    logic [7:0] display_data;

    always_ff @(posedge clk or posedge reset) begin
        if (reset) display_data <= 8'h00;
        else if (done) display_data <= rx_data;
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

    logic [3:0] hex_digit;

    always_comb begin
        case (digit_idx)
            2'd0: hex_digit = display_data[3:0];  // 1의 자리
            2'd1: hex_digit = display_data[7:4];  // 16의 자리
            2'd2: hex_digit = 4'h0;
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
            4'h0: seg_out = 7'b100_0000;
            4'h1: seg_out = 7'b111_1001;
            4'h2: seg_out = 7'b010_0100;
            4'h3: seg_out = 7'b011_0000;
            4'h4: seg_out = 7'b001_1001;
            4'h5: seg_out = 7'b001_0010;
            4'h6: seg_out = 7'b000_0010;
            4'h7: seg_out = 7'b111_1000;
            4'h8: seg_out = 7'b000_0000;
            4'h9: seg_out = 7'b001_0000;
            4'hA: seg_out = 7'b000_1000;
            4'hB: seg_out = 7'b000_0011;
            4'hC: seg_out = 7'b100_0110;
            4'hD: seg_out = 7'b010_0001;
            4'hE: seg_out = 7'b000_0110;
            4'hF: seg_out = 7'b000_1110;
            default: seg_out = 7'b111_1111;
        endcase
    end

endmodule
