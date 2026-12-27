**<ins>UART Research and Writeup:</ins>**

**Background on the UART-**

A UART is a Universal Asynchronous Receiver/Transmitter. The UART works by linking through two wires, crossed over. Each device's TX pin connects with the other's RX pin, so that data can flow in both direction at once. There is no clock wire since they decide on a speed ahead of time which is known as the "Baud Rate" as well as the shape of each frame. Each side keeps track of time with its own personal clock.

The Frame-

When nothing is being sent, the line sits high which signals 'idle'. To send one character, the transmitter goes through this whole process:
1. Pull the line low for one bit time, signaling the start bit. It tells the receiver that a frame is beginning.
2. Sends the data bits, one bit time each, with the least significant bit first.
3. Drives the line high for one bit time signaling the stop bit, and it returns the line back to being idle.

The frame itself is 10 bits long, counting for the start and stop bits. So for example, if one were to send the letter A which is (0100001), it goes onto the wire as 1 0 0 0 0 1 0 as the lowest bit leaves first. So in total it will be the start bit (0), 1 0 0 0 0 1 0, then the stop bit (1).

Baud Rate-

Since the UART is asynchronous, both sides need to be matching in speed, known as the "baud rate". The way that I found mine is based off of CLKS_PER_BIT = clock frequency / baud rate. So for a 50MHz clock at 115200 baud, that is about 434 clocks per bit. In the simulation I used 8 to keep the waveforms short however.

Metastability and the Synchronizer-

The incoming RX wire changes at times unrelated with the receiver's clock. If it changes right at a clock edge, a flip-flop can be left in a in-between state for a short time which is known as metastability, and the logic it reads will be unpredictable. Because of this, I implemented a two flip-flop synchronizer. The first flip flop may catch the signal mid-change, and the second gives it a full clock cycle to settle before the rest of the design uses it.

**Design of the UART-**

Both modules of the UART follow the same patterns with the four states being IDLE, START, DATA, and STOP, a clock counter to measure the bit time, a bit index, and a shift register.

The counter runs from 0 up to CLKS_PER_BUT-1. Because it starts at 0, that range allows it to be exactly CLKS_PER_BIT amount of clocks. The counter is then sized with $clog2(CLKS_PER_BIT) which gives the number of bits needed to count that high, so the width can adjust automatically when the parameter changes.

With the shift register, rather than indexing into the data byte, both modules move the data through a shift register one position at a time.

Transmitter (uart_tx)- 

Ports   Direction   Purpose
clk     input       The system clock
rst     input       Resets back to a known state
start   input       One-clock long pulse to indicate sending a bit now.
data    input       the byte to send
tx      output      the serial line
busy    output      This becomes high when the frame is currently in progress.

In the IDLE state, the line is held high. One start arrives, the tx saves a copy of data into the shift register, pulls tx low for the start bit and moves to START state. Each later state holds the line for CLKS_PER_BIT clocks and then moves on.

One of the most important lines is these two used in START and DATA:

tx <= shreg[0];
shreg <= shreg >> 1;

The first line puts the lowest remaining bit on the wire. The second shifts the register right, so the next bit moves into position 0. Eight repetitions of this sends the whole byte, with the lowest bit first. The busy output is simply just state != IDLE, so whatever drives the transmitter knows how to start another byte too early.

Receiver (uart_rx)-

Ports   Direction   Purpose
clk     input       The system clock
rst     input       Resets back to a known state
rx      input       The serial line coming in
data    output      The byte that is being received
valid   output      One-clock pulse when data holds a new byte
frame_err  output   This is high if the stop bit was 0.

The receiver does 5 different things in order-
1. It first synchronizes, with rx going through two flip-flops to allow the data to settle, and the rest of the design only uses the synchronized copy known as rx_s. This adds a delay of two clocks onto everything, but the delay is the same for every bit, so the sample points stay evenly spaced.
2. It then detects the start. It stays in IDLE, waiting for the rx_s to go low to signal it to move to START.
3. Then it confirms the start. It does this by going into the START state, then counting about half a bit ( (CLKS_PER_BIT-1/2 which for example would be 3 if CLKS_PER_BIT is 8). If the line is still low at that point, the start bit is real and the receiver knows to move on. However, if the line goes back to high, it was a glitch and the receiver will go back to IDLE state.
4. Finally it collects the data. In the DATA state, the counter restarts from 0, so each full bit period moves the sample point from the middle of one bit to the middle of the next so that the signal is the most stable (versus taking samples at a clock edge which could lead to an in between). Each sample is then added with this line:

shreg <= {rx_s, shreg[DATA_BITS-1:1]};

The new bit enters on the left and the older bits slide right. The first bit that arrives (bit 0) keeps moving right until, after 8 bits it sits in the position 0. This undoes the lowest bit first ordering so that we can restore the original byte.

5. The last thing it has to do is finish by going into the STOP state. In STOP, one more full bit period brings the receiver to the middle of the stop bit. It copies the shift register to data, pulses valid for one clock, sets frame_err if the stop bit was not 1, and returns back to the IDLE state so that it is ready for the next start bit while the line may still be in high.


**Verification-**

I used multiple different testbenches for the UART, and tested the modules separately. First, I tested the TX through a simple testbench that sends the letter A once and is checked by looking at the waveform in EPWave. Next, I worked with the RX and acted as a transmitter by driving rx by hand, then checking data, frame_err, and the number of valid pulse to see if it received properly. Finally I connected the tx and rx modules together on one wire and sent five test bytes that were specifically chosen as they can catch common mistakes, such as stuck bits or bit-order reversals (00, FF, 55, AA, and 41). Then I sent all 256 possibly byte values back to back so that I could see every possible situation.

Timings in the testbenches-

In the simulations, the clock flips every 5 time units, so one clock is 10 units. With CLKS_PER_BIT = 8, one UART bit is 80 units and a 10 bit frame is a whole 800 units. I had to keep track of the running total when using the delays. Furthermore, inputs change on the falling edge instead, such as the RX testbench changing rx on negedge clk, away from the rising edges that the receiver samples on, so that they don't conflict with each other.

Results-

The TX test finished at time 945, which matches the expected timing, since the frame starts at 45 and lasts 800 units, and the test bench then waits 100 more, totaling 945. In the loopback waveform, tx_data steps through the test sequence and the rx_data follows one whole byte behind it, since it updates in the middle of the stop bit, jsut before the next byte is loaded. Valid pulses once per byte, and the stop bit leads straight into the next start bit with no gap. After testing in EPWave on EDAplayground, all of the testbenches ran without any failures on the simulator.




