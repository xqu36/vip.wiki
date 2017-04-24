# Arty Health Monitor and Power Control
The ARTIX-7 35T FPGA (Arty) development board is used to send and receive a response signal to the Zed board to check if the Zed board is functional. Once every hour, the Arty will send a signal (0 or 1) to the Zed and wait 1 minute for it to respond. If the Zed is functional, it will send back the same signal. If the Zed is hung up in a process or has crashed (i.e. doesn't send back the signal), the Arty will turn off the power relay, cutting power to the Zed. After 5 seconds, the Arty will re-power the Zed. Also, once a day, the Arty will completely reboot the system, allowing the Zed to reset for the next 24 hour period.

## VHDL Implementation of State Machine
The Arty uses a VHDL implementation of a simple Moore state machine to determine when it should send either a '1' or a '0' to the ZED board, to control the relay that supplies power to the ZED, and to determine what the Arty should do based on what signal the ZED sends back. The following table shows the state transitions for the state machine. Each Moore output is solely dependent on the current state of the machine and each 'X' in the inputs indicate a 'do not care' input.

![ARTY Transition Table](https://drive.google.com/open?id=0B_vb3w0HCTrpa0pidlBsaEJuQmM)

## VHDL RTC Simulation
There is need for a real time clock (RTC) to keep track of a full 24 hour peroid. In the current iteration (as of 04/23/2017), the team chose to not implement a RTC do to time constraints and method by which the available RTCs communicate (I2C) with the board. To suppliment, a code was written to simulate the RTC. The first step was to cut the 100MHz clock signal that was provided by the ARTY into a more usable 1Hz signal. Then create a counter that simulates a 24 hour period. The code can be seen below.

'''
