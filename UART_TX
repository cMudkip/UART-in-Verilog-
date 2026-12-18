module uart_tx #(
  parameter CLKS_PER_BIT = 434, //clk_freq / baud which would be 50mhz / 115200 = roughly 434
  parameter DATA_BITS = 8 //bit width
)(
  input wire clk, // the system clock
  input wire rst, // reset, which when high, resets everything back to a start state
  input wire start, //pulses high for 1 clock cycle as a way to say to send the byte at this moment
  input wire [DATA_BITS-1:0] data, //our byte we are sending
  output reg tx,
  output wire busy //this is high whle the byte is being sent so that the uart wont start while another is actively going.
  
);
  
  localparam IDLE = 2'd0, //waits for the start pulse, where the line is set to high
  START = 2'd1, //sending the start bit (line low for 1 cycle)
  DATA = 2'd2, //sending the 8 bits of data over
  STOP = 2'd3; //sends the stop bit (line back to high
  
  reg [1:0] state; //this allows us to determine which state our UART is in
  
  reg [$clog2(CLKS_PER_BIT)-1:0] clk_cnt; // I use clog2(CLKS_PER_BIT) to find how many bits are needed to count up to the CLKS_PER_BIT
  
  reg [$clog2(DATA_BITS)-1:0] bit_idx; // this is the bit index which tracks which data bit that the UART is on
  reg [DATA_BITS-1:0] shreg; // shift register which is a copy of the data that we shift right one position at a time. This means that shreg[0] is the next bit to send
  
  assign busy = (state != IDLE); // busy is whenever the state is not idle
  
  
  always @(posedge clk) begin
    
    if (rst) begin
      // Reset: put everything back to the start condition
      state <= IDLE;
      tx <= 1'b1;
      clk_cnt <= 0;
      bit_idx <= 0;
      shreg <= 0;
      
    end else begin
      case (state) //begin certainthings based on the state
        
        
        IDLE: begin 
        //when IDLE is started, the tx should be high and clock count and bit index should stay 0 until something changes that (START)
             
          tx <= 1'b1;
          clk_cnt <= 0;
          bit_idx <= 0;
          
          if (start) begin
            // 
            shreg <= data; //saves a copy of the byte
            tx <= 1'b0; //changes the line to LOW indicating a start bit
            state <= START; //moves into START state
            
          end
          
        end
        
        
        START: begin
          //when START starts, the tx should send the lowest bit first
          if (clk_cnt == CLKS_PER_BIT-1) begin
            
            clk_cnt <= 0;
            tx <= shreg[0];
            shreg <= shreg >> 1; // shift right so that next bit moves into shreg[0]
            state <= DATA; //change to DATA state
            
          end else begin
            
            clk_cnt <= clk_cnt + 1; // if its not done it will keep counting
            
          end
          
        end
        
        
        DATA: begin
          
          if (clk_cnt == CLKS_PER_BIT-1) begin 
            
            clk_cnt <= 0;
            
            if (bit_idx == DATA_BITS-1) begin
              // at this point we have finished our last data bit, so we now send the stop bit
              tx <= 1'b1; //line goes high now which indicates our stop bit
              state <= STOP;
              
            end else begin
              // if theres more bits to go then we can put the next one on the wire
              tx <= shreg[0];
              shreg <= shreg >> 1;
              bit_idx <= bit_idx + 1;
              
            end
            
          end else begin
            
            clk_cnt <= clk_cnt + 1;
            
          end
          
        end
        
        STOP: begin
          
          if (clk_cnt == CLKS_PER_BIT-1) begin
            
            clk_cnt <= 0;
            state <= IDLE; //finishes the operations 
            
          end else begin
            
            clk_cnt <= clk_cnt + 1;
            
          end
          
        end
        
      endcase
            
    end
          
  end
        
endmodule
