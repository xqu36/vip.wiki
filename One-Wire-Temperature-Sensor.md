## Background
The 1-wire is a serial protocol that allows communication over a single data line. Similar to other communication protocols, a master device communicates to one or more slave devices, but only over the single data line. Each slave device has a unique ID that is set when the device is manufactured and cannot be altered. This 64-bit number serves as the address for the device. Because the protocol is active low (i.e. bus is normally high and goes low to communicate), 1-wire devices can be powered parasitically through an on-board capacitor that gets charged while the line is high. [This artice](https://www.maximintegrated.com/en/app-notes/index.mvp/id/1796) gives a great introduction to the protocol.

## PYNQ Microbrewery 
In this project, the [DS18B20 Digital Thermometer](https://datasheets.maximintegrated.com/en/ds/DS18B20.pdf) is used for collecting temperature data from the various tanks in the brewing process. For our purposes, the parasitic power functionality will not be used. The end design goal is to create a hardware module for the PYNQ that handles all of the timing and controls of this 1-wire temperature sensor.

## Spring 2018 Progress
The goal of this semester was to integrate a hardware module into the base overlay of the PYNQ build. A [hardware IP module](https://github.gatech.edu/llerner3/vip/tree/master/brewery/THD-one-wire/one-wire-vivado-repo) was developed by Phil Toms in v2015.1 of Vivado. An attempt was made over the course of much of the semester to port his IP into v2017.4 with little success. Strategies tried included: automated Vivado upgrade, rebuilding the IP using AXI IP Integrator, and manually copying and pasting code over. In mid-semester, some headway was made, and a test block diagram was built using what was assumed to be a working IP.  
      [[images/ow_test_block.png]]  
A bit-stream was generated and exported to SDK, where a bare-metal helloworld file provided by Phil was used to test the IP. No sensor was detected, indicating the IP was not communicating to the external pin. A multimeter was used to verify no activity on the expected output pin. By the end of the semester, it was determined that a potential cause of failed communication could be a change in how Vivado handles building AXI IP. An attempt was made to repackage the original IP, editing out extra memory mapped buses. The bitstream was again generated and the hardware was exported to SDK.  An ILA (Vivado's internal logic analyzer) was setup in the last week of the semester.  
      [[images/logicap1.png]]  
Also in the last week, a working [PL Module](https://github.gatech.edu/llerner3/vip/tree/axi_ow/brewery/sb_axi_ow) written by Shawn Bainbridge was attempted to be integrated into the base overlay.

## Next Steps
* Continue with ILA testing with test block design
* Determine what is not needed in Brewery base overlay and remove to simplify block design and reduce build time