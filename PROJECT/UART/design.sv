// Code your design here
`timescale 1ns/1ps

// ------------------ UART Transmitter ------------------
module uart_tx (
    input wire clk,
    input wire rst,
    input wire tx_start,
    input wire [7:0] tx_data,
    output reg tx,
    output reg tx_done
);
    parameter CLKS_PER_BIT = 10;

    reg [3:0] bit_index = 0;
    reg [7:0] clk_count = 0;
    reg [9:0] tx_shift = 10'b1111111111;
    reg tx_busy = 0;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            tx <= 1'b1;
            tx_done <= 1'b0;
            tx_busy <= 0;
            clk_count <= 0;
            bit_index <= 0;
        end else begin
            if (tx_start && !tx_busy) begin
                tx_busy <= 1;
                tx_shift <= {1'b1, tx_data, 1'b0}; // stop, data, start
                clk_count <= 0;
                bit_index <= 0;
                tx_done <= 0;
            end else if (tx_busy) begin
                if (clk_count < CLKS_PER_BIT - 1) begin
                    clk_count <= clk_count + 1;
                end else begin
                    clk_count <= 0;
                    tx <= tx_shift[bit_index];
                    bit_index <= bit_index + 1;

                    if (bit_index == 9) begin
                        tx_busy <= 0;
                        tx_done <= 1;
                        tx <= 1;
                    end
                end
            end else begin
                tx_done <= 0;
            end
        end
    end
endmodule

// ------------------ UART Receiver ------------------
module uart_rx (
    input wire clk,
    input wire rst,
    input wire rx,
    output reg [7:0] rx_data,
    output reg rx_done
);
    parameter CLKS_PER_BIT = 10;

    reg [3:0] bit_index = 0;
    reg [7:0] clk_count = 0;
    reg [7:0] rx_shift = 0;
    reg rx_busy = 0;
    reg rx_d1 = 1, rx_d2 = 1;

    typedef enum logic [1:0] {
        IDLE,
        START,
        DATA,
        DONE
    } state_t;

    state_t state = IDLE;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            rx_data <= 8'h00;
            rx_done <= 0;
            state <= IDLE;
            clk_count <= 0;
            bit_index <= 0;
            rx_shift <= 0;
            rx_d1 <= 1;
            rx_d2 <= 1;
        end else begin
            rx_d1 <= rx;
            rx_d2 <= rx_d1;

            case (state)
                IDLE: begin
                    rx_done <= 0;
                    if (rx_d2 == 0) begin  // Start bit detected
                        state <= START;
                        clk_count <= CLKS_PER_BIT / 2;
                    end
                end

                START: begin
                    if (clk_count == CLKS_PER_BIT - 1) begin
                        clk_count <= 0;
                        bit_index <= 0;
                        rx_shift <= 0;
                        state <= DATA;
                    end else begin
                        clk_count <= clk_count + 1;
                    end
                end

                DATA: begin
                    if (clk_count == CLKS_PER_BIT - 1) begin
                        clk_count <= 0;
                        rx_shift <= {rx_d2, rx_shift[7:1]};  // Shift in from MSB side
                        bit_index <= bit_index + 1;

                        if (bit_index == 7) begin
                            state <= DONE;
                        end
                    end else begin
                        clk_count <= clk_count + 1;
                    end
                end

                DONE: begin
                    rx_data <= rx_shift;
                    rx_done <= 1;
                    state <= IDLE;
                end
            endcase
        end
    end
endmodule
