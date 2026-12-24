module tb;
  reg clk = 0;
  reg rst = 1;
  reg rx = 1;
  
  wire [7:0] data;
  wire valid;
  wire frame_err;
  
  integer errors = 0; // counts the number of checks failed
  integer valid_count = 0; //counts the number of valid bits the receiver received 
  integer sent_count = 0; // counts how many good byte were sent
  
  uart_rx #(.CLKS_PER_BIT(8)) instance1(
    .clk(clk),
    .rst(rst),
    .rx(rx),
    .data(data),
    .valid(valid),
    .frame_err(frame_err)
  );
  
  always #5 clk = ~clk; // every 5 time units, the clk flips
  
  
  always @(posedge clk) begin
    //this will count every valid pulse, so that I can see if the receiver reported too many or too little bytes
    if (valid) valid_count <= valid_count + 1;
  end
  
  
  
  
  task send_and_check(input [7:0] b);
    // our task is to act as a transmitter, sending one byte and then checking if the receiver got it 
    // The rx changes on negedge rather than posedge since it already looks for rising edges, so this allows it to keep our changes away from the moment the receiver is looking
    integer i;
    reg ok;
    begin
      
      sent_count = sent_count + 1;
      ok = 1;
      
      rx = 0; // start
      repeat (8) @(negedge clk); // for 8 clocks it holds, aka one bit time
      
      for (i = 0; i < 8; i = i + 1) begin
        rx = b[i]; // gets the last bit first, just like the real tx
        repeat (8) @(negedge clk);
      end
      
      rx = 1; // stop
      repeat (8) @(negedge clk);
      
      if (data !== b) begin
        $display("FAIL: sent %h, received %h", b, data);
        errors = errors + 1;
        ok = 0;
      end
      
      if (frame_err !== 1'b0) begin
        $display("FAIL (%h): frame_err was set", b);
        errors = errors + 1;
        ok = 0;
      end
      
      if (valid_count != sent_count) begin
        $display("FAIL (%h): expected %0d valid pulses but saw %0d", b, sent_count, valid_count);
        errors = errors + 1;
        ok = 0;
      end
      
      if (ok) $display("PASS: %h", b);
      
    end
    
  endtask
  
  
  
  task send_glitch;
    begin
      
      rx = 0;
      repeat (2) @(negedge clk); //low for two clocks
      rx = 1;
      repeat (16) @(negedge clk); // idle for 2 bit times
      
      if (valid_count != sent_count) begin
        $display("FAIL: glitch was treated as a byte");
        errors = errors + 1;
      end else begin
        $display("Pass: glitch ignored");
      end
      
    end
  endtask
  
  initial begin
    
    $dumpfile("dump.vcd");
    $dumpvars(0, tb);
    
    #20 rst = 0; //in 20 time units release reset
    
    repeat (4) @(negedge clk); // a few idle clocks before the first byte
    
    
    send_and_check(8'h41); // should return PASS: 41
    send_and_check(8'h00); // should return PASS: 00
    send_and_check(8'hFF); // should return PASS: ff
    send_and_check(8'h55); // should return PASS: 55
    send_and_check(8'hAA); // should return PASS: aa
    
    send_glitch; //checks for glitches
    
    send_and_check(8'h3C); // should return PASS: 3c
    
    if (errors == 0) $display("All tests passed!!");
    else $display("%0d ERRORS", errors);
    
    $finish;
    
  end
  
  initial begin
    #100000;
    $display("TIMEOUT: simualtion has taken too long");
    $finish;
  end
  
endmodule
