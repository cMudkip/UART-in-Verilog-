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



*STILL NEED TO FINISH THE DESIGN AND VERIFICATION EXPLANATIONS*
*STILL NEED TO FINISH THE DESIGN AND VERIFICATION EXPLANATIONS*
*STILL NEED TO FINISH THE DESIGN AND VERIFICATION EXPLANATIONS*


