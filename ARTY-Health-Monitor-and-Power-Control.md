# Arty Health Monitor and Power Control
The ARTIX-7 35T FPGA (Arty) development board is used to send and receive a response signal to the Zed board to check if the Zed board is functional. Once every hour, the Arty will send a signal (0 or 1) to the Zed and wait 1 minute for it to respond. If the Zed is functional, it will send back the same signal. If the Zed is hung up in a process or has crashed (i.e. doesn't send back the signal), the Arty will turn off the power relay, cutting power to the Zed. After 5 seconds, the Arty will re-power the Zed. Also, once a day, the Arty will completely reboot the system, allowing the Zed to reset for the next 24 hour period.

## VHDL Implementation of State Machine
The Arty uses a VHDL implementation of a simple Moore state machine to determine when it should send either a '1' or a '0' to the ZED board, to control the relay that supplies power to the ZED, and to determine what the Arty should do based on what signal the ZED sends back. The following table shows the state transitions for the state machine. Each Moore output is solely dependent on the current state of the machine and each 'X' in the inputs indicate a 'do not care' input.

![ARTY Transition Table](https://drive.google.com/open?id=0B_vb3w0HCTrpa0pidlBsaEJuQmM)

## VHDL RTC Simulation
There is need for a real time clock (RTC) to keep track of a full 24 hour peroid. In the current iteration (as of 04/23/2017), the team chose to not implement a RTC do to time constraints and method by which the available RTCs communicate (I2C) with the board. To suppliment, a code was written to simulate the RTC. The first step was to cut the 100MHz clock signal that was provided by the ARTY into a more usable 1Hz signal. Here clk is high for 50000000 cycles and low for 50000000 cylces creating the needes 1 Hz signal.

```
    process(clock)
    begin
        if clock'EVENT AND clock = '1' then
            count <= count + 1;
            if count = 50000000 then
                clk <= not clk;
                count <= 1;
            end if,
        end if;
    end process;
```
Then create a counter that simulates a 24 hour period. The code can be seen below.
```
    process(clk)
    begin
        if clk'EVENT AND clk = '1' then
            if reset = '1' then
                sec = 0;
                min = 0;
                hour = 0;
            else
                sec <= sec + 1;
                if sec = 59 then
                    sec <= 0;
                    min <= min + 1;
                    if min = 59 then
                        min <= 0;
                        hour <= hour + 1;
                        if hour = 23 then
                            hour <= 0;
                        end if;
                    end if;
                end if;
            end if;
        end if;
    end process;
```
## Future Work
The next step in this process will be to incorporate the RTC into the ARTY board. Also, there is need to connect the ‘OFlag’ and ‘reset’ outputs to the ZED via GPIO connections. The board itself will need to be fitted to the layout of the node in such a way that makes the ZED and other components accessible. Lastly, there will be need to create a signal that informs the ZED to end its processes. This will remove the need to re-write the sentinal.sh script that is already in the main build.

Looking even further down the road, it will make sense to use ARTY as the main health and status monitor for the ZED board. This will include implementing some of the ideas discussed in the [[Health Monitoring and Status Updates]] wiki page.