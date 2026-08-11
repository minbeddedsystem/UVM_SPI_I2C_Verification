`timescale 1ns / 1ps

module button_debounce (
    input  logic clk,
    input  logic reset,
    input  logic btn_in,
    output logic btn_out
);
    // 20ms debounce
    parameter CNT_MAX = 2_000_000;
    logic [$clog2(CNT_MAX)-1:0] cnt;
    logic btn_sync0, btn_sync1;
    logic btn_stable, btn_prev;

    // synchronizer
    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            btn_sync0 <= 0;
            btn_sync1 <= 0;
        end else begin
            btn_sync0 <= btn_in;
            btn_sync1 <= btn_sync0;
        end
    end

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            cnt        <= 0;
            btn_stable <= 0;
        end else begin
            if (btn_sync1 != btn_stable) begin
                if (cnt == CNT_MAX - 1) begin
                    btn_stable <= btn_sync1;
                    cnt        <= 0;
                end else begin
                    cnt <= cnt + 1;
                end
            end else begin
                cnt <= 0;
            end
        end
    end

    always_ff @(posedge clk or posedge reset) begin
        if (reset) btn_prev <= 0;
        else btn_prev <= btn_stable;
    end

    assign btn_out = btn_stable & ~btn_prev;

endmodule
