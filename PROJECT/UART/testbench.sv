// Code your testbench here
// or browse Examples

// ------------------ Testbench ------------------
module uart_tb;
    reg clk = 0;
    reg rst;
    reg tx_start;
    reg [7:0] tx_data;
    wire tx_done;
    wire tx_line;
    wire [7:0] rx_data;
    wire rx_done;

    always #5 clk = ~clk; // 100MHz Clock => 10ns period

    uart_tx #(.CLKS_PER_BIT(10)) tx_inst (
        .clk(clk),
        .rst(rst),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx(tx_line),
        .tx_done(tx_done)
    );

    uart_rx #(.CLKS_PER_BIT(10)) rx_inst (
        .clk(clk),
        .rst(rst),
        .rx(tx_line), // loopback
        .rx_data(rx_data),
        .rx_done(rx_done)
    );

    initial begin
        $dumpfile("uart.vcd");
        $dumpvars(0, uart_tb);

        rst = 1;
        tx_start = 0;
        tx_data = 8'h00;
        #20;
        rst = 0;

        // Send first byte
        #50;
        tx_data = 8'b10;
  // Transmit 0xA5
        tx_start = 1;
        #10;
        tx_start = 0;

        wait(rx_done);
      $display("Received data: %b ,Transmited data: %b", rx_data ,tx_data);

        // End simulation
        #100;
        $finish;
    end
endmodule
