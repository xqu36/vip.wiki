# Dead Man Switch
## Overview
In order to ensure the proper functioning of the PYNQ board and its peripherals, it is necessary to implement basic health monitoring functionality.  The dead man switch is a useful health monitoring tool; its purpose is to reboot the FPGA if it ever becomes unresponsive.  This will ensure that the data being collected by the connected sensors is not being corrupted by a malfunctioning FPGA.  Additionally, the FPGA will be power cycled once daily to catch any errors that are not caught by the sentinel script.

Since it is very difficult—and poor practice—to have hardware monitor its own health, an Arduino Nano is used to “watchdog” the PYNQ board.  Most of the actual functionality is implemented on the Arduino and not the PYNQ/FPGA.
## Software Overview
This section gives a general plan of the various scripts running on both the Arduino and the PYNQ board and discusses their functionality and how they interact with each other.
### Arduino
* DeadMan.ino
    * Controls the majority of the health monitoring functions
    * Connects to an RTC (Real Time Clock) to initiate health check routine every hour
    * Sends a signal to the FPGA and waits for a “handshake” response
    * If no response is received, sends a reset signal to the FPGA and trips the power relay
### PYNQ
* startupHandshake.sh
    * Shell script on PYNQ
    * Runs upon PYNQ startup
    * Calls handshakePoll.py
    * File location: /etc/init.d/startupHandshake.sh
* handshakePoll.py
    * Python script
    * Polls the PMOD ports on the PYNQ for a received signal
    * Upon receiving the signal, it performs a “handshake” and sends a signal back to the Arduino
    * File location: /home/xilinx/scripts/handshakePoll.py

Both of these scripts are self-documenting and relatively simple when compared to deadMan.ino.
## Hardware Connections
There are three main groups of wired connections required for full communication and functionality of the dead man switch: the connections between the Arduino and the PYNQ, the connections between the PYNQ and a power relay, and the connections between the Arduino and the power relay.
### Arduino/PYNQ Connections
There are three required connections between the Arduino and the PYNQ for the dead man switch to work properly: a transmit signal, a receive signal, and a transmit signal from the Arduino to force a shutdown routine.  This code snippet from deadMan.ino shows the declaration of the proper Arduino ports:
```C
    // Outgoing pin for health monitoring. Connects to PMOD A0 
    const int deadManTx = 2;
    // Pin 4 is the only input pin to be set in the rc.local
    // in the /etc directory of the OS. Recieves signal from
    // PYNQ to stop a healthcheck reset.
    // Connects to PMOD A1 on PYNQ.
    const int deadManRx = 4;
    // Output signal to indicate a forced shutdown of the board
    // is occuring.
    // FPGA will powerdown and wait for power cycle after
    // receiving this signal.
    // Connects to PMOD A2 on PYNQ.
    const int forceDown = 6;
```

The PMOD ports on the PYNQ act as GPIO pins and can be used to receive basic signals from an outside source—in this case, the Arduino.
### PYNQ/Power Relay Connections
The PYNQ will be powered by an external power source that fits inside the sensor box enclosure.  The power will pass through a power relay prior to reaching the PYNQ board.  The power relay serves as a way to perform a hard reset on the PYNQ board by completely cutting power supplied to it.  Figure 1 shows the model of power relay used.

![Figure 1.  A power relay with all necessary pins for controlling power flow to the PYNQ board.](https://a2delectronics.ca/wp-content/uploads/2017/04/2017-04-15_3961.jpg)

The power relay takes a signal that is connected to COM (Common) and routes it through either NC (Normally Closed) or NO (Normally Open) depending on the position of the magnetic switch inside the power relay.  When a low signal is sent to the IN pin, the switch flips, and NO is connected to COM and NC is open.  Otherwise, NC is connected to COM and NO is open.

The power supply is connected to COM on the power relay.  COM is the signal that is sent through either NC or NO depending on the position of the internal switch.  The power input on the PYNQ board is connected to NC on the power relay.  This ensures that power is always being supplied to the PYNQ board unless it is intentionally cut off.
### Arduino/Power Relay Connections
A digital out pin on the Arduino is used to send a low signal to the IN pin on the power relay if the FPGA is unresponsive and needs to be hard reset.  The following example code snippet supplies power to the VCC pin on the power relay and also sends a low signal to the IN pin on the power relay:
```C
void setup() {
    pinMode(27, OUTPUT);
    pinMode(29, OUTPUT);
    pinMode(8, OUTPUT);
}

void loop() {
    digitalWrite(27, LOW);
    digitalWrite(29, HIGH);
    digitalWrite(8, LOW);

    delay(500);
}
```

When the low signal is sent, the internal switch inside the power relay flips and connects COM and NO, while leaving NC open.
## DeadMan.ino Script
The deadMan.ino Arduino script controls most of the health monitoring and shutdown commands for the dead man switch.  The setup( ) function runs each time the Arduino is powered on, while the loop( ) function will run continuously once programmed.

All pins are defined with a description under the variable definitions header of the code. The only additional definition is the ‘tmElements_t tm;’, defines the time elements structure which is created as part of the setTime( ) function, with the ‘tm’ pointer. All entries in the structure can be accessed using the tm.[field] method. The setTime function calls on the second script which is located in the enclosure folder.

setup( ) performs all of the initialization functions for the rest of the script. All of the pins must be assigned an I/O mode, and the serial connection is established. The setTime( ) function on line 46 is the last call of the setup function. setTime( ) should by default be commented out, but will need to be enabled for during the programming process, which is covered in detail in the programming section.

The first lines of the loop( ) function are initializing the states of all the I/O pins. This is done in the loop( ) and not in the setup( ) function so that default states are set each cycle. Additionally, the time and date is printed to the serial connection for development and debugging purposes.  This is shown in the following code snippet:
```C
  // Initializing all pin values.
  digitalWrite(forceDown, LOW);
  digitalWrite(relayControl, HIGH);
  digitalWrite(deadManTx, LOW);
  // Grabbing current time from RTC.
  RTC.read(tm);
  // Printing time and data for development.
  Serial.print(tm.Hour);
  Serial.write(':');
  Serial.print(tm.Minute);
  Serial.write(':');
  Serial.print(tm.Second);
  Serial.println();
```

The first if statement consists of the health check and reboot actions, as shown in the following code snippet:
```C
  // HEALTH CHECK FUNCTION
  //
  // Checks once per hour to make sure the FPGA is responsive.
  if(tm.Second == 00 && tm.Minute == 00){
    // Sets signalMatch and missionAbort to the current value of 
    // deadManRx for comparisson values to deteremine health of board.
    signalMatch = digitalRead(deadManRx);
    missionAbort = digitalRead(deadManRx);
    // Health monitor flag activated.
    digitalWrite(deadManTx, HIGH);
    // Countdown sequence. If the value of deadManRx is not flipped before 900 seconds
    // the health check sequence will recycle the power of the board.
    for(countDown = 0; countDown < 900; countDown ++) {
      delay(1000);
      // If statement activated if health of board is ok and no reset needed.
      if(missionAbort != signalMatch) {
        digitalWrite(deadManTx, LOW);
        break;
      } else {
        Serial.write("Houston, we have a problem.");
        Serial.println();
      }
      // If statement for an unresponsive board, recycles power and waits one second.
      if(countDown == 899 ) {
        digitalWrite(relayControl, LOW);
        digitalWrite(deadManTx, LOW);
        delay(1000);
        break;
      }
    }
  }
```

The if statement only runs when both the second and minute values are 00, which occurs at the beginning of every hour. ‘signalMatch’ is set to the current value of the input from the FPGA, ’deadManRx’. ‘missionAbort’ is also set to the current value of the FPGA output so that the two are equal. The script then sets the ‘deadManTx’ value high, which should cause the FPGA to respond.

The Arduino then enters a waiting loop for 900 cycles, each cycle one second long, awaiting a signal from the FPGA by checking the ‘deadManRx’ signal. If the FPGA responds, the value of ‘signalMatch’, and ‘missionAbort’, will no longer be equal, and the script enters the exit if statement. The exit statement deactivates the ‘deadManTx’ signal and breaks out of the countdown loop.

Should the loop iterate through all 900 cycles, the power is cycles by setting the ‘relayControl’ value low, and the script then resets back to default states for all variables.

The second if statement performs the forced shutdown routine. The statement runs once a day, and starts by sending a high signal to the FPGA through the ‘forceDown’ pin. When the FPGA receives the signal, it will perform a ‘power off’ command, and wait for the Arduino to cycle the power. Once the signal has been sent, the Arduino waits for two minutes to allow the shutdown process to occur, and then cycles the power, and returns all pins to the default states.  Not shown in the above code snippet is a line of code that additionally trips the power relay and hard resets the PYNQ board.
## Programming and Setup (RTC)
Programming the Arduino must be done with the RTC connected to the controller.  If the RTC is not attached when the ‘setTime( )’ function is called the time will be set to 0:00. This will result in the board initiating a reset immediately after being powered off. The RTC setup instruction can be found on the Power Circuit and Arduino Controls wiki page.

Once the circuit is setup, the board must be programmed twice for the system to work properly. First, enable the ‘setTime( )’ function in the ‘setup( )’ section of the script, and program the device. Before disconnecting the power from the board, comment out the ‘setTime()’ function, and immediately program the board again. This will ensure that the correct time has been programmed to the board, and that the system isn't resetting back to the original time with each power cycle.

Also note, that because of the way the Arduino draws power, the programming should occur with the RTC attached, but without being placed into the full power circuit. If the Arduino attempts to draw power from the USB connection while installed in the full power circuit it can lead to possible shorts on the micro-controller.
## Future Work
The dead man switch implementation in its current state has room for improvements in the following areas:
* A RTC has not yet been physically implemented.  The code infrastructure for a RTC to work is included in DeadMan.ino and SetTime.ino, so this should be relatively easy to implement.
* The current implementation uses a simple 1-bit handshake between the Arduino and the PYNQ.  Future implementations might make use of a state machine to test PYNQ responsiveness.
* Currently, only a hard reset has been implemented using a power relay.  Future implementations could add a soft reset option by utilizing the corresponding pin in DeadMan.ino.