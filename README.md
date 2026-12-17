# UART-in-Verilog-
This is UART made in verilog which contains a transmitter(TX) and a receiver(RX) file as well as many comments in the files that underline my thought process while writing this.

After designing the Transmitter:
I had a lot of problems of keeping up with the new concepts that I was learning through making this project such as the reasoning behind using %clog2(n) to count up. Furthermore, I found that at some points of designing the states of the transmitter, I would lose track of the needs of the state such like making sure that tx <= shreg[0] and then making shreg <= shreg >> 1. I find that it makes sense later as the tx is taking a new value each time and shreg is making sure that its always moving to the next value in the data byte, but I find that the methods in doing so is very interesting as its a solution that I wouldn't have first thought of.
