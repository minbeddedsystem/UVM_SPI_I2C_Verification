`timescale 1ns / 1ps

module I2C_Slave_top (
    input  logic       clk,
    input  logic       reset,
    input  logic [6:0] my_addr,
    input  logic [7:0] tx_data,
    output logic [7:0] rx_data,
    output logic       rx_valid,
    output logic       tx_req,
    output logic       busy,
    input  logic       scl,
    inout  wire        sda
);

    logic sda_o;
    logic sda_i;

    assign sda_i = sda;
    assign sda   = sda_o ? 1'bz : 1'b0;

    I2C_Slave U_I2C_SLAVE (
        .clk     (clk),
        .reset   (reset),
        .my_addr (my_addr),
        .tx_data (tx_data),
        .rx_data (rx_data),
        .rx_valid(rx_valid),
        .tx_req  (tx_req),
        .busy    (busy),
        .scl     (scl),
        .sda_o   (sda_o),
        .sda_i   (sda_i)
    );

endmodule


module I2C_Slave (
    input  logic       clk,
    input  logic       reset,
    input  logic [6:0] my_addr,
    input  logic [7:0] tx_data,
    output logic [7:0] rx_data,
    output logic       rx_valid,
    output logic       tx_req,
    output logic       busy,
    input  logic       scl,
    output logic       sda_o,
    input  logic       sda_i
);

    logic scl_s0, scl_s1, scl_s2;
    logic sda_s0, sda_s1, sda_s2;

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            scl_s0 <= 1'b1;
            scl_s1 <= 1'b1;
            scl_s2 <= 1'b1;

            sda_s0 <= 1'b1;
            sda_s1 <= 1'b1;
            sda_s2 <= 1'b1;
        end else begin
            scl_s0 <= scl;
            scl_s1 <= scl_s0;
            scl_s2 <= scl_s1;

            sda_s0 <= sda_i;
            sda_s1 <= sda_s0;
            sda_s2 <= sda_s1;
        end
    end

    logic scl_sync;
    logic sda_sync;

    assign scl_sync = scl_s2;
    assign sda_sync = sda_s2;

    logic scl_d;
    logic sda_d;

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            scl_d <= 1'b1;
            sda_d <= 1'b1;
        end else begin
            scl_d <= scl_sync;
            sda_d <= sda_sync;
        end
    end

    logic scl_rise;
    logic scl_fall;
    logic i2c_start;
    logic i2c_stop;

    assign scl_rise  = (~scl_d) & scl_sync;
    assign scl_fall  = scl_d & (~scl_sync);

    assign i2c_start = scl_sync & sda_d & (~sda_sync);
    assign i2c_stop  = scl_sync & (~sda_d) & sda_sync;

    typedef enum logic [2:0] {
        IDLE      = 3'd0,
        ADDR      = 3'd1,
        ADDR_ACK  = 3'd2,
        DATA_W    = 3'd3,
        DATA_ACK  = 3'd4,
        DATA_R    = 3'd5,
        DATA_RACK = 3'd6
    } i2c_state_e;

    i2c_state_e state;

    logic [7:0] shift_reg;
    logic [2:0] bit_cnt;

    logic rw_bit;
    logic addr_match;

    logic ack_seen_high;
    logic master_ack;

    assign busy = (state != IDLE);

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            state         <= IDLE;
            shift_reg     <= 8'h00;
            bit_cnt       <= 3'd0;

            rw_bit        <= 1'b0;
            addr_match    <= 1'b0;
            ack_seen_high <= 1'b0;
            master_ack    <= 1'b0;

            rx_data       <= 8'h00;
            rx_valid      <= 1'b0;
            tx_req        <= 1'b0;

            sda_o         <= 1'b1;
        end else begin
            rx_valid <= 1'b0;
            tx_req   <= 1'b0;

            if (i2c_stop) begin
                state         <= IDLE;
                bit_cnt       <= 3'd0;
                ack_seen_high <= 1'b0;
                master_ack    <= 1'b0;
                sda_o         <= 1'b1;
            end else if (i2c_start) begin
                state         <= ADDR;
                shift_reg     <= 8'h00;
                bit_cnt       <= 3'd0;
                ack_seen_high <= 1'b0;
                master_ack    <= 1'b0;
                sda_o         <= 1'b1;
            end else begin
                case (state)
                    IDLE: begin
                        sda_o <= 1'b1;
                    end

                    ADDR: begin
                        sda_o <= 1'b1;

                        if (scl_rise) begin
                            shift_reg <= {shift_reg[6:0], sda_sync};

                            if (bit_cnt == 3'd7) begin
                                rw_bit        <= sda_sync;
                                addr_match    <= (shift_reg[6:0] == my_addr);

                                bit_cnt       <= 3'd0;
                                ack_seen_high <= 1'b0;
                                state         <= ADDR_ACK;
                            end else begin
                                bit_cnt <= bit_cnt + 1'b1;
                            end
                        end
                    end

                    ADDR_ACK: begin
                        if (scl_fall && !ack_seen_high) begin
                            if (addr_match) begin
                                sda_o <= 1'b0;  // ACK
                            end else begin
                                sda_o <= 1'b1;  // NACK
                            end
                        end else if (scl_rise) begin
                            ack_seen_high <= 1'b1;
                        end else if (scl_fall && ack_seen_high) begin
                            ack_seen_high <= 1'b0;

                            if (addr_match) begin
                                if (rw_bit) begin
                                    // Read
                                    tx_req    <= 1'b1;
                                    shift_reg <= tx_data;
                                    bit_cnt   <= 3'd0;
                                    state     <= DATA_R;
                                    sda_o     <= tx_data[7];
                                end else begin
                                    // Write
                                    bit_cnt <= 3'd0;
                                    state   <= DATA_W;
                                    sda_o   <= 1'b1;
                                end
                            end else begin
                                state <= IDLE;
                                sda_o <= 1'b1;
                            end
                        end
                    end

                    DATA_W: begin
                        sda_o <= 1'b1;

                        if (scl_rise) begin
                            shift_reg <= {shift_reg[6:0], sda_sync};

                            if (bit_cnt == 3'd7) begin
                                rx_data       <= {shift_reg[6:0], sda_sync};
                                rx_valid      <= 1'b1;

                                bit_cnt       <= 3'd0;
                                ack_seen_high <= 1'b0;
                                state         <= DATA_ACK;
                            end else begin
                                bit_cnt <= bit_cnt + 1'b1;
                            end
                        end
                    end

                    DATA_ACK: begin
                        if (scl_fall && !ack_seen_high) begin
                            sda_o <= 1'b0;  // ACK
                        end else if (scl_rise) begin
                            ack_seen_high <= 1'b1;
                        end else if (scl_fall && ack_seen_high) begin
                            ack_seen_high <= 1'b0;
                            bit_cnt       <= 3'd0;
                            state         <= DATA_W;
                            sda_o         <= 1'b1;
                        end
                    end

                    DATA_R: begin
                        if (scl_fall) begin
                            if (bit_cnt == 3'd7) begin
                                bit_cnt       <= 3'd0;
                                ack_seen_high <= 1'b0;
                                master_ack    <= 1'b0;
                                state         <= DATA_RACK;
                                sda_o         <= 1'b1;
                            end else begin
                                sda_o     <= shift_reg[6];
                                shift_reg <= {shift_reg[6:0], 1'b0};
                                bit_cnt   <= bit_cnt + 1'b1;
                            end
                        end
                    end

                    DATA_RACK: begin
                        sda_o <= 1'b1;

                        if (scl_rise) begin
                            master_ack    <= ~sda_sync;
                            ack_seen_high <= 1'b1;
                        end else if (scl_fall && ack_seen_high) begin
                            ack_seen_high <= 1'b0;

                            if (master_ack) begin
                                tx_req    <= 1'b1;
                                shift_reg <= tx_data;
                                bit_cnt   <= 3'd0;
                                state     <= DATA_R;
                                sda_o     <= tx_data[7];
                            end else begin
                                state <= IDLE;
                                sda_o <= 1'b1;
                            end
                        end
                    end

                    default: begin
                        state         <= IDLE;
                        bit_cnt       <= 3'd0;
                        ack_seen_high <= 1'b0;
                        master_ack    <= 1'b0;
                        sda_o         <= 1'b1;
                    end

                endcase
            end
        end
    end

endmodule
