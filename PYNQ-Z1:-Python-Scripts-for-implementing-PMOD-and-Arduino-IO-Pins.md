# Using PYNQ-Z1 PMOD and ARDUINO Library
- - -
## Purpose
This wiki explains how to write python scripts to interface with the PMOD and Arduino IO pins on the PNYQ-Z1 board.  
Note: Be sure to read [101: PYNQ Peripherals, Persistent Startup Scripts, & File Transfers wiki](https://github.gatech.edu/llerner3/vip/wiki/101:-PYNQ-Peripherals,-Persistent-Startup-Scripts,-&-File-Transfers) to learn how to transfer files and run scripts from the board before using this guide

## Getting Started
The PYNQ documentation page goes into full detail about the [PMOD peripherals](https://pynq.readthedocs.io/en/v2.1/pynq_libraries/pmod.html) and [Arduino peripherals](https://pynq.readthedocs.io/en/v2.1/pynq_libraries/arduino.html). 
In a short summary. 
PYNQ has a PMOD A and PMOD B with pins organized:  
![PMOD Header](https://drive.google.com/file/d/1IB-5tqYwEktjQoc0LjfByR-6irAO6qOg/view?usp=sharing) 

The Arduino Pins are with pins organized in these two sections: 
![Arduino Shield](https://drive.google.com/file/d/1IwL11Au_s1J8gT4jIGIqlaQjI7xmhibi/view?usp=sharing) 

Arduino pin numbers 0 - 13 are on the lower row that correspond D0 - D13  labelled on the board. Pin numbers 14 - 19 are on the upper row that correspond to A0 - A5 labelled on the board.

## Xilinx/PYNQ Github and PYNQ Package
The Xilinx/PYNQ GitHub contains all of source code for the files located in the PYNQ library. By navigating to PYNQ/pynq/lib located [here](https://github.com/Xilinx/PYNQ/tree/master/pynq/lib), the PMOD and ARDUINO subdirectories contain the respective packages that are in the base overlay. This wiki explains how to implement [pmod_io.py](https://github.com/Xilinx/PYNQ/blob/master/pynq/lib/pmod/pmod_io.py) and [arduino_io.py](https://github.com/Xilinx/PYNQ/blob/master/pynq/lib/arduino/arduino_io.py) located in each package. The drivers that control the peripherals for PMOD and Arduino can also be found under the pynq Package tab in the pynq.lib subsection on the documentation page [here](https://pynq.readthedocs.io/en/v2.1/pynq_package/pynq.lib.html) 

## Writing Scripts for IO

### Initialize Base Overlay
First, the base overlay must be loaded before the an instance of the Microblaze can be accessed.

    from pynq import Overlay
    from pynq.overlays.base import BaseOverlay
    Overlay("base.bit").download()
    base = BaseOverlay("base.bit")

With these imports and assignments, base will be used to create the Microblaze instance

### Assigning pins
Using the constructor methods for pmod_io.py and arduino_io.py, the pins can be initialized. First the PMOD_IO or Arduino_IO must be imported.
The import statement for PMOD_IO and Arduino_IO are below:   
`from pynq.lib import Pmod_IO`.  
`from pynq.lib.arduino import Arduino_IO`

The IO constructor takes in three parameters: Microblaze instance, index of pin, and direction of signal.
The code below will control PMODA's pin 0 as and output.  
`pin0 = Pmod_IO(base.PMODA, 0, 'out')`
The code below will control Arduino's D0 as and output.   
`pin0 = Arduino_IO(base.ARDUINO, 0, 'out')`

### IO Functions
The pmod_io.py and arduino_io.py has three functions: write() , read(), and _state().   
**write()** takes in a 0 or 1 to represent sending a low or high value to the off board device. It only works when pin is initialized to the out direction.  
`pin0.write(1)`. 
**read()** returns the data sent to the pin. It only works when the pin is initialized to the in direction.  
`pin0.read()`. 
**_state()** returns the state of the pin during either writing or reading. 
`pin0._state()`. 
Full documentation and source code can be found on the Github mentioned above

## Example
### PMOD IO Test
The example code below initializes pin0 on the PMOD B peripheral. The code will continue to write 0 to the pin while switch 0 is off and 1 while switch 0 is on. The script will stop when button 0 is pressed or Control-C.
 
    # Make sure the base overlay is loaded
    from pynq import Overlay
    from pynq.overlays.base import BaseOverlay
    Overlay("base.bit").download()
    base = BaseOverlay("base.bit")

    from pynq.lib import Pmod_IO
    from pynq.lib import Switch
    from pynq.lib import Button
    from time import sleep

    pin0 = Pmod_IO(base.PMODB, 0, 'out')
    sws = Switch(0)
    btn = Button(0)

    print(pin0._state())


    while True:
        if sws.read():
            pin0.write(1)
            print(pin0._state())

        if not sws.read():
            pin0.write(0)
            print(pin0._state())

        if btn.read():
            break

    print('done')

Note: To implement the Arduino_IO all that needs to be changed is the import statement for Arduino_IO and creating a Microblaze instance for arduino using base.ARDUINO instead.