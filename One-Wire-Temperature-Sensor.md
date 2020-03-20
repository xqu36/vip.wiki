## Background
The 1-wire is a serial protocol that allows communication over a single data line. Similar to other communication protocols, a master device communicates to one or more slave devices, but only over the single data line. Each slave device has a unique ID that is set when the device is manufactured and cannot be altered. This 64-bit number serves as the address for the device. Because the protocol is active low (i.e. bus is normally high and goes low to communicate), 1-wire devices can be powered parasitically through an on-board capacitor that gets charged while the line is high. [This artice](https://www.maximintegrated.com/en/app-notes/index.mvp/id/1796) gives a great introduction to the protocol.

## PYNQ Microbrewery 
In this project, the [DS18B20 Digital Thermometer](https://datasheets.maximintegrated.com/en/ds/DS18B20.pdf) is used for collecting temperature data from the various tanks in the brewing process. For our purposes, the parasitic power functionality will not be used. The end design goal is to create a hardware module for the PYNQ that handles all of the timing and controls of this 1-wire temperature sensor.

## Spring 2018 Progress
The goal of this semester was to integrate a hardware module for the 1-wire control into the base overlay of the PYNQ build. A [hardware IP module](https://github.gatech.edu/llerner3/vip/tree/master/brewery/THD-one-wire/one-wire-vivado-repo) was developed by Phil Toms in v2015.1 of Vivado. Porting directly over showed an IP with extra AXI busses.  
<p align="center">
    [[images/toms_ow.png]]
</p>  
An attempt was made over the course of much of the semester to port his IP into v2017.4 with little success. Strategies tried included: automated Vivado upgrade, rebuilding the IP using AXI IP Integrator, and manually copying and pasting code over. In mid-semester, some headway was made, and a test block diagram was built using a rebuilt version of Phil's original design.  
<p align="center">
    [[images/ow_test_block.png]]
</p>  
A bit-stream was generated and exported to SDK, where a bare-metal [helloworld](https://github.gatech.edu/llerner3/vip/blob/master/brewery/THD-one-wire/one-wire-vivado-repo/) file provided by Phil was used to test the IP. No sensor was detected, indicating the IP was not communicating to the external pin. A multimeter was used to verify no activity on the expected output pin. By the end of the semester, it was determined that a potential cause of failed communication could be a change in how Vivado handles building AXI IP. An attempt was made to repackage the original IP, editing out the extra memory mapped buses. The bitstream was again generated and the hardware was exported to SDK.  An ILA (Vivado's internal logic analyzer) was setup in the last week of the semester. The M_AXI_periph (axi interconnect) showed the correct signals being sent during the "Search ROMs" procedure from the hellowworld file. No change occurred on the IO buffer, as seen in the picture below. 
<p align="center">
    [[images/logicap1.png]]
</p> 
This semesters final version of both the project and IP can be found here. Also in the last week, a working IP written by Shawn Bainbridge was attempted to be integrated into the base overlay.

## Next Steps
* Continue with ILA testing with test block design
    * probe the internal signals of IP to see where signals are getting lost
* Determine what is not needed in Brewery base overlay and remove to simplify block design and reduce build time