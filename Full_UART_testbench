module tb;
  reg clk = 0;
  reg rst = 1;
  reg start = 0;
  
  reg [7:0] tx_data = 0;
  
  wire serial_line;
  wire busy;
  
  wire [7:0] rx_data;
  wire valid;
  wire frame_err;
  
  integer errors = 0;
  integer i;
  
  uart_tx #(.CLKS_PER_BIT(8)) u_tx(
    .clk(clk),
    .rst(rst),
    .start(start),
    .data(tx_data),
    .tx(serial_line),
    .busy(busy)
  );
  
  uart_rx #(.CLKS_PER_BIT(8)) u_rx(
    .clk(clk),
    .rst(rst),
    .rx(serial_line),
    .data(rx_data),
    .valid(valid),
    .frame_err(frame_err)
  );
  
  always #5 clk = ~clk; // clock flips every 5 units
  
  //task: sends 1 byte through the TX and check if the RX also got the same byte
  task send_and_check(input [7:0] b);
    begin
      
      @(negedge clk);
      tx_data = b;
      start = 1;
      
      @(negedge clk);
      start = 0;
      
      @(posedge valid); // wait for receiver tto say a new byte is ready
      #1; // lets the data and frame_err finish updating
      
      if (rx_data !== b) begin
        $display("FAIL: sent %h, received %h", b, rx_data);
        errors = errors + 1;
      end
      
      if (frame_err !== 1'b0) begin
        $display("FAIL (%h): frame_err was set", b);
        errors = errors + 1;
      end
      
      wait (!busy); //lets the transmitter finish its stop bit before its next byte
      
    end
  endtask
  
  initial begin
    
    $dumpfile("dump.vcd");
    $dumpvars(0, tb);
    
    #20 rst = 0; // releases the reset
    repeat (4) @(negedge clk); // a few clock idles first
    
    
    //sends a few bytes to test
    send_and_check(8'h41);
    send_and_check(8'h00);
    send_and_check(8'hFF);
    send_and_check(8'h55);
    send_and_check(8'hAA);
    
    
    //this now sends every possible byte back to back
    for (i = 0; i < 256; i = i + 1) begin
      send_and_check(i[7:0]);
    end
    
    if (errors == 0) $display("ALL TESTS PASSED");
    else $display("%0d ERRORS", errors);
    
    $finish;
    
  end
  
  //stops the sim if it gets stuck and takes too long
  initial begin
    #1000000;
    $display("FAIL: The design took too long");
    $finish;
  end
  
endmodule
    
