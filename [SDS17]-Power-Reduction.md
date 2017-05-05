> __Related pages:__

> [SAMD Core Power Reduction Issues](https://github.com/arduino/ArduinoCore-samd/issues/142#issuecomment-223061918n)

> [RTC Zero SAMD Core Library](https://github.com/arduino-libraries/RTCZero/blob/master/examples/SleepRTCAlarm/SleepRTCAlarm.ino)

> [ATMEL Power Reduction Application Note](http://www.atmel.com/Images/Atmel-42248-SAM-D20-Power-Measurements_ApplicationNote_AT04188.pdf)

> [Fixing Sleep Mode External Interrupts](https://borkedlabs.com/blog/2014/06-28-asf-samd20samd21-external-interrupts-in-standby-and-the-side-effect-of-debugging/)

### SAMD21 Power reduction

##### Sleep Mode

Using the LowPower Arduino libraries, the device can be placed into a sleep mode which will significantly reduce the power drain of the SAMD21 board. The unit uses registry entries to determine the mode of sleep to enter

##### Current Testing

Current testing has been successful in using the sleep mode to reduce the power consumption to 3mA while powered down for the mcu board only. This measurement was taken using tools that are accurate only to 1mA. This power draw includes disconnecting the power LED, as well shutting off most of the pin power pads.
