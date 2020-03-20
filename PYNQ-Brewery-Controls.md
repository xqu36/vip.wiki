Welcome to the PYNQ Brewery Controls home page.

To get started check out the [Brewing and System Overview Page](brewing_page)! There you'll find a primer on the brewing process and the various controls the team will be developing. Below is a diagram of the general layout that the team will be using in the development process.

![mash_step](https://github.gatech.edu/sbainbridge3/vip/blob/master/wiki/images/brew_system_mash.png)

## Spring 2018 Progress
Below are links to individual pages for progress made over Spring 2018 semester:
* Austin Condict
    * [PYNQ 101: Peripherals, Persistent Startup Scripts, & File Transfers](https://github.gatech.edu/llerner3/vip/wiki/101:-PYNQ-Peripherals,-Persistent-Startup-Scripts,-&-File-Transfers)
    * [[How To: Extend the Pynq Z1 Base Overlay and Utilize MMIO for BRAM Accesses]]
    * My pertinent code directories:
        * [brewery/DS18B20](https://github.gatech.edu/llerner3/vip/tree/master/brewery/DS18B20)
        * [brewery/MMIO Test](https://github.gatech.edu/llerner3/vip/tree/master/brewery/MMIO%20Test)
    * Links to helpful resources for use upon project continuation:
        * [Controlling 1-Wire Devices w/ Python](http://docs.micropython.org/en/v1.8.2/esp8266/esp8266/tutorial/onewire.html)
        * [MicroPython's OneWire Driver Repository](https://github.com/micropython/micropython/tree/master/drivers/onewire)
        * [DS18B20 Data Sheet](https://datasheets.maximintegrated.com/en/ds/DS18B20.pdf)
        * [Details on temp sensor commands and memory layout](https://tushev.org/articles/arduino/10/how-it-works-ds18b20-and-arduino)
        * [DS18B20 Design Resources](https://www.maximintegrated.com/en/products/sensors-and-sensor-interface/DS18B20.html)
        * [1-Wire Protocol](http://playground.arduino.cc/Learning/OneWire)
        * [owpython library](http://owfs.sourceforge.net/owpython.html)
        * [1-Wire filesystem man page](http://owfs.org/index.php?page=ds18b20)
* Nikhil Dhanda
    * [[Microbrewery Web based GUI]]
* Peter Drum
    * [[PYNQ Board Whitelisting]]
    * [[Adding Values to Whitelist]]
* Sanjay John
    * [[Routines for Brewery]]
    * [[How to: Write Python Scripts for interfacing with PYNQ Z1 PMOD and Arduino IO Pins]]
* Jason Koo
    * [[Microbrewery Web based GUI]]
* Brian Mull
    * [[One Wire Temperature Sensor]]

### Remaining Tasks 
* Work related to Austin and Sanjay's brew process APIs:
    1. Optimize and expand on code for sensor and valve classes to guarantee correctness of intent and full functionality coverage
    2. Assimilate all control modules into segmented subroutine scripts and a comprehensive `ControlEverythingRoutine.py` that should make use of the subroutine calls 
    3. Construct a fully-automated, event-driven brew process routine simulator and Python simulations for component subroutines (to be called via GUI inputs) that will use the interface modules we have built
    4. Fabricate dummy data sets for each simulation to test boundary conditions and ensure code is ready for use with real peripherals
    5. A master-controller class will need to be designed for communications between the GUI and back-end, providing realtime event triggers (this may be for Nikhil or delegated to someone else)
    6. Perform integration tests once DS18B20 Python API can be successfully implemented with Shawn and Brian's IP module