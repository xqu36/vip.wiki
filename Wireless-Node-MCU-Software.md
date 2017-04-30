## SAMD21 Microcontroller

The SAMD21 Mini Breakout is an ARM M0 based device with more memory and communication capability than the Arduino based boards that have been used as part of the VIP course. For the initial prototype device, 22% of the memory space, and all of the pins except for All of the hardware specifications can be found [in the datasheet](https://cdn.sparkfun.com/datasheets/Dev/Arduino/Boards/Atmel-42181-SAM-D21_Datasheet.pdf). 

When preparing to use the MCU to recreate this project, or for other projects, first setup the programming IDE of your choice. The information and instructions detailed here is based on using the Arduino IDE, but the ATMEL Studio, Keil, or other suites which support ARM architecture should also be usable.

If following this guide, start by following the Arduino IDE setup instructions, install the listed libraries, adjust the configuration files, and load the board with the following code. If you do not setup the configuration files first, then the board will load with the incorrect setup and fail to work correctly.

### Arduino IDE Software Setup

Spark fun has an excellent write up regarding setting up the Arduino IDE to use the SAMD21 Mini breakout located [here](https://learn.sparkfun.com/tutorials/samd21-minidev-breakout-hookup-guide/setting-up-arduino). The only issue to highlight in addition to the information in this guide is the frequency of the IDE not successfully writing to the board. 

Normally when writing to the board, it takes multiple attempts to program, however if after four or five tries an error continues to occur, there is most likely another issue. Some of the items that prevented writing to the board include any terminal actively accessing the board, having multiple sketches open at the same time, or the board not entering the programming state. If the board does not enter the programming state, indicated by the blue and yellow LED lights remaining consistently on, double tap the reset button in quick succession to manually enter the state.

If the board has already been programmed with a sketch which disables the USB function of the board, which is the case in most of the released versions of the low power code, programming mode will have to be entered manually, as the IDE can't send a successful change signal.

### Settings and Configuration Changes

### Program States 

***

> [SAMD21 Controller INO Code](https://github.gatech.edu/llerner3/vip/blob/VIP_Spring2017/wirelessLowPowerNode/samd21_setup_4_19_3mA_sleep/samd21_setup_4_19_3mA_sleep.ino)

> []()


