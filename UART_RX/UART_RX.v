module uart_rx #(
  //How the rx works:
  //Theres a synchronizer by using two flip flops in a row, it gives the incoming wire time to settle which delays by two clocks. This then applies to every bit equally.
  //The rx finds the middle of the start bit so when rx_s goes low, the receiver knows to mvoe to start and count about half a bit (CLKS_PER_BIT-1/2). If the line is still low then it is a real start bit and moves into the START state. Otherwise, it goes back to IDLE.
  //The rx samples in the middle of each bit rather than at the end or beginning because it is the most safe there.
  //The line shreg <= {rx_s, shreg[DATA_BITS-1:1]}; joins the bits together and new bits go leftmost and the old bits slide one place to the right.
  // Once the rx gets to the STOP state, one more full bit period takes it to the middle of the stop bit. Then the receiver copies shreg into data, pulses the valid for one clock cycle and also checks frame_err as long as the stop bit wasn't 1 to chekc for errors. Then is can go back to being IDLE.
  
  parameter CLKS_PER_BIT = 434, // this matches the TX's settings
  parameter DATA_BITS = 8
)(
  input wire clk, // clock
  input wire rst, // reset
  input wire rx, // the line thats coming in
  output reg [DATA_BITS-1:0] data, // the byte that we received
  output reg valid, //pulses high for 1 cycle when data holds a new byte
  output reg frame_err //goes high if the stop bit was 0, this is for errors
);

  reg rx_sync1;
  reg rx_sync2;
  
  always @(posedge clk) begin
    
    if (rst) begin
      rx_sync1 <= 1'b1; //the line idles high so we can reset to 1
      rx_sync2 <= 1'b1;
    
    end else begin
      rx_sync1 <= rx; //first flop
      rx_sync2 <= rx_sync1; //second flop
    
    end
    
  end
  
  wire rx_s = rx_sync2;
  
  localparam IDLE = 2'd0, //waits for the line to go low
  START = 2'd1, //waits half a bit, then checks the line is still low
  DATA = 2'd2, // checks each data bit in the middle of its time slot
  STOP = 2'd3; // checks the stop bit, then reports the byte
  
  reg [1:0] state; //finds which state we are in
  
  reg [$clog2(CLKS_PER_BIT)-1:0] clk_cnt; // counts the clock within the bit
  
  reg [$clog2(DATA_BITS)-1:0] bit_idx; // which data bit we are collecting
  reg [DATA_BITS-1:0] shreg; //the bits collect here as they arrive from the tx
  
  always @(posedge clk) begin
    
    if (rst) begin
      // RESET; sends everything back to start
      state <= IDLE;
      clk_cnt <= 0;
      bit_idx <= 0;
      shreg <= 0;
      data <= 0;
      valid <= 1'b0;
      frame_err <= 1'b0;
      
    end else begin
      
      valid <= 1'b0; // by default valid is 0; when STOP runs it becomes 1
      
      case (state) //do certain things based on which state we are in
        
        IDLE: begin
          
          
          //when waiting for a signal we have to keep everything clear and waiting for the drop signal
          clk_cnt <= 0;
          bit_idx <= 0;
          
          if (rx_s == 1'b0) begin
            
            state <= START;
            
          end
          
        end
        
        START: begin
          
          
          //wait until halfway through the start bit start begin
          
          if (clk_cnt == (CLKS_PER_BIT-1)/2) begin
            
            if (rx_s == 1'b0) begin
              clk_cnt <= 0;
              state <= DATA;
              
            end else begin
              
              state <= IDLE;
            
            end
          
          end else begin
            
            clk_cnt <= clk_cnt + 1; //if not halfway yet then it continues to count
            
          end
              
        end
         
        
        DATA: begin
          //wait one full bit period, then it can start to sample.
          
          if (clk_cnt == CLKS_PER_BIT-1) begin
            
            clk_cnt <= 0;
            shreg <= {rx_s, shreg[DATA_BITS-1:1]}; //the new bit enters from the left and slides down to the right side
            
            if (bit_idx == DATA_BITS-1) begin
              // once at the last data bit we check for the stop bit
              state <= STOP;
            
            end else begin
              
              bit_idx <= bit_idx + 1;
            
            end
          
          end else begin
            
            clk_cnt <= clk_cnt + 1;
          
          end
        
        end
              
        STOP: begin
          //wait 1 more bit period so we are in the middle of the stop bit
          if (clk_cnt == CLKS_PER_BIT-1) begin
            
            clk_cnt <= 0;
            data <= shreg; //give the completed byte out
            valid <= 1'b1; // one clock pulse to notify the bit is finished and ready
            frame_err <= ~rx_s; // the stop bit should be 1 so this will flag errors
            state <= IDLE; // back to waiting for another; the line stays high for a bit longer so this doesnt retrigger
            
          end else begin
            
            clk_cnt <= clk_cnt + 1;
            
          end
          
        end
              
      endcase
              
    end 
             
  end
              
endmodule
              
      
  
