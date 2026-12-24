module tb;
  reg clk = 0;
  reg rst = 1;
  reg start = 0;
  
  reg [7:0] data = 0; // byte to send
  
  wire tx;
  wire busy;
  
  uart_tx #(.CLKS_PER_BIT(8)) instance1(
    .clk(clk),
    .rst(rst),
    .start(start),
    .data(data),
    .tx(tx),
    .busy(busy)
  );
  
  always #5 clk = ~clk; // this is for the clock so that every 5 time units the clock flips. Since the full cycle from low to high takes 10 units, the rising edges would happen at 5, 15, 25 time units
  
  initial begin
    
    $dumpfile("dump.vcd"); // this is to name the output file for GTKWave
    $dumpvars(0, tb); // records every signal of the testbench.
    //these are to setup the waveform recording. 
    
    #20 rst = 0; // from 0 to 20 time units the reset is held high and the design is in idle phase. Then after that the reset is back to low. At 20, it releases the reset so that the design can now run.
    
    #20 data = 8'h41; //inputs the letter A
    start = 1;
    
    #10 start = 0; //at 50 time units start is dropped to 0 so that the design and can start sending the data
    
    wait(!busy);
    
    #100 $finish;
  
  end
  
endmodule
