## Background
The 1-wire is a serial protocol that allows communication over a single data line. Similar to other communication protocols, a master device communicates to one or more slave devices, but only over the single data line. Each slave device has a unique ID that is set when the device is manufactured and cannot be altered. This 64-bit number serves as the address for the device. Because the protocol is active low (i.e. bus is normally high and goes low to communicate), 1-wire devices can be powered parasitically through an on-board capacitor that gets charged while the line is high. [This artice](https://www.maximintegrated.com/en/app-notes/index.mvp/id/1796) gives a great introduction to the protocol.

## PYNQ Microbrewery 
In this project, the [DS18B20 Digital Thermometer](https://datasheets.maximintegrated.com/en/ds/DS18B20.pdf) is used for collecting temperature data from the various tanks in the brewing process. For our purposes, the parasitic power functionality will not be used. The end design goal is to create a hardware module for the PYNQ that handles all of the timing and controls of this 1-wire temperature sensor.

## Spring 2018 Progress

## Next Steps