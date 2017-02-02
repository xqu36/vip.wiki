> __Related pages:__

> [Arduino Power Consumption](https://learn.sparkfun.com/tutorials/reducing-arduino-power-consumption)

> [Atmega328p Power Reduction](http://www.home-automation-community.com/arduino-low-power-how-to-run-atmega328p-for-a-year-on-coin-cell-battery/)

### Arduino Nano Power Reduction
##### Sleep Mode

Using the LowPower Arduino libraries, the device can be placed into a sleep mode which will significantly reduce the power drain of the Arduino board. Estimated values using the Arduino Mini Pro indicates that the power draw after removing the voltage regulator and power LED can be reduced to under 5uA. 

##### Current Testing

Current testing has been successful in using the sleep mode to reduce the power consumption to 2mA while powered down. This measurement was taken using tools that are accurate only to 1mA, and actual consumption may be less. This power draw includes an active power LED, as well as keeping the voltage regulator intact.
