`timescale 1ns / 1ps

module spi_slave (
    input  logic       clk,
    input  logic       reset,
    input  logic [7:0] tx_data,
    output logic [7:0] rx_data,
    output logic       done,
    input  logic       sclk,
    input  logic       mosi,
    output logic       miso,
    input  logic       ss_n
);

    typedef enum logic [1:0] {
        IDLE = 2'b00,
        DATA,
        STOP
    } spi_state_e;

    spi_state_e state;

    logic sclk_d1, sclk_d2;
    logic rise, fall;
    logic [7:0] tx_shift_reg;
    logic [7:0] rx_shift_reg;
    logic [2:0] bit_cnt;

    assign rise = sclk_d1 & ~sclk_d2;
    assign fall = ~sclk_d1 & sclk_d2;

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            sclk_d1 <= 1'b0;
            sclk_d2 <= 1'b0;
        end else begin
            sclk_d1 <= sclk;
            sclk_d2 <= sclk_d1;
        end
    end

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            state <= IDLE;
            tx_shift_reg <= 0;
            rx_shift_reg <= 0;
            rx_data <= 0;
            bit_cnt <= 0;
            done <= 0;
        end else begin
            done <= 0;
            case (state)
                IDLE: begin
                    if (!ss_n) begin
                        tx_shift_reg <= tx_data;
                        rx_shift_reg <= 0;
                        bit_cnt <= 0;
                        state <= DATA;
                    end
                end

                DATA: begin
                    if (ss_n) begin
                        state <= IDLE;
                    end else begin
                        // rise
                        if (rise) begin  // mode 0 : rising에서 샘플링
                            rx_shift_reg <= {rx_shift_reg[6:0], mosi};
                            if (bit_cnt == 7) begin
                                rx_data <= {rx_shift_reg[6:0], mosi};
                                state   <= STOP;
                            end else begin
                                bit_cnt <= bit_cnt + 1;
                            end
                        end
                        // fall
                        if (fall) begin  // mode 0 : falling에서 shift
                            tx_shift_reg <= {tx_shift_reg[6:0], 1'b0};
                        end
                    end
                end

                STOP: begin
                    done  <= 1'b1;
                    state <= IDLE;
                end

                default: state <= IDLE;
            endcase
        end
    end

    assign miso = ss_n ? 1'bz : tx_shift_reg[7];

endmodule
