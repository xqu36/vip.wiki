
## Wireless Node General Information

The goal of the wireless sensor node project was to design a battery powered sensor unit which can be mobile or stationary with a extended life expectancy with no maintenance. Through the use of a secondary BLE capable collection device, the unit data can be collected from the wireless node without direct access to the node, at a range of up to fifty meters.

> __Related Project Pages:__

>[Power Reduction](https://github.gatech.edu/llerner3/vip/wiki/%5BSDS17%5D-Power-Reduction)

>[Hardware, Schematics, and Devices](https://github.gatech.edu/llerner3/vip/wiki/Wireless-Node-Hardware-and-Devices)

>[MCU Software and Program States](https://github.gatech.edu/llerner3/vip/wiki/Wireless-Node-MCU-Software)

>[Collector Setup and Information](https://github.gatech.edu/llerner3/vip/wiki/Wireless-Node-Collector-Setup-and-Script)

>[Low Power Wake Up Mechanisms](https://github.gatech.edu/llerner3/vip/wiki/Wireless-Node-Wake-Up)

***

### Getting Started

If you are recreating the wireless sensor node project, or building a similar prototype, start by reading over and setting up the [hardware devices](https://github.gatech.edu/llerner3/vip/wiki/Wireless-Node-Hardware-and-Devices). After completing the hardware setup, program the MCU with the latest [software release](https://github.gatech.edu/llerner3/vip/wiki/Wireless-Node-MCU-Software), and prepare a [collection unit](https://github.gatech.edu/llerner3/vip/wiki/Wireless-Node-Collector-Setup-and-Script).

In order to make changes and program the board, review the setup section of the MCU and software programming page. 
### Operating Specifications

As of May 2017, the current device operates at an average of 11.9mW per hour. Sensors collect location, data, time, pressure, temperature, and three axis accelerometer data. The system can use up to a 4gb SD card formatted with a fat16 file system, which will hold more than a month of data points.

The unit can collect and transmit data in CSV, or an easy to read parsed mode, and saves data in a .txt format. BLE data transmission allows for the device to transmit at distances greater than 10 meters, at an estimated speed of up to 10kbps.


### Known Issues

* [May 2017] The BT data transmission rate falls below the desired 10kbps, and well below the BLE standard maximum of 1Mbps. The current issue could be in the method in which the BLE is being used, which is as a UART pass through, which grabs individual bytes at a time. No analysis or testing has been performed on this issue.

* [May 2017] BT transmission fails to connect and send data when multiple active BLE devices are present within the collection device range. The current collection script is written to find and connect to the first open BLE supported device it finds, causing the unit to attempt to connect to devices which are not setup for serial transmission, and error out. The connection method will need to be adjusted, or completely changed in order to allow for specific device connections.


> __Related Documents:__

> Latest Project Summary ( [pdf](/llerner3/vip/wiki/doc/seniorDesignSpring17/EmbeddedSystemsandConfigurableComputing-WSUSummaryFinal-S17Update.pdf) | [docx](/llerner3/vip/wiki/doc/seniorDesignSpring17/EmbeddedSystemsandConfigurableComputing-WSUSummaryFinal-S17Update.docx) )

> Written Proposal ( [pdf](/llerner3/vip/wiki/doc/seniorDesignSpring17/ECE4011_Project_Proposal_RFID_Sensor_Node.pdf) | [docx](ECE4011_Project_Proposal_RFID_Sensor_Node.docx) )

> Final Written Report ( [pdf](/llerner3/vip/wiki/doc/seniorDesignSpring17/ECE4012_Project_Report_CCandES.docx.pdf) | [docx](/llerner3/vip/wiki/doc/seniorDesignSpring17/ECE4012_Project_Report_CCandES.docx) )

> Final Presentation ( [pdf](/llerner3/vip/wiki/doc/seniorDesignSpring17/wireless_sensor_node_final.pdf) | [pptx](/llerner3/vip/wiki/doc/seniorDesignSpring17/wireless_sensor_node_final.pptx) )

> Project Inventory and Budget ( [pdf](/llerner3/vip/wiki/doc/seniorDesignSpring17/ES_CC_SDS17_Budget_Ordering_List.pdf) | [xlsx](/llerner3/vip/wiki/doc/seniorDesignSpring17/ES_CC_SDS17_Budget_Ordering_List.xlsx) )


> __Related Issues:__

> [TS12011 Breakout Board Purchasing](https://github.gatech.edu/llerner3/vip/issues/268)

> [WISP Requirements](https://github.gatech.edu/llerner3/vip/issues/260)

> [MCU Limitations and Replacement Suggestions](https://github.gatech.edu/llerner3/vip/issues/254)

> __Additional Links:__

> [SAMD21 Mini Breakout Setup Guide](https://learn.sparkfun.com/tutorials/samd21-minidev-breakout-hookup-guide)


```
Datasheets

https://cdn-shop.adafruit.com/datasheets/GlobalTop-FGPMMOPA6H-Datasheet-V0A.pdf

http://cds.linear.com/docs/en/datasheet/3108fc.pdf

http://www.mouser.com/ds/2/360/S882Z_E-20950.pdf

http://www.ti.com/product/BQ25570/datasheet

http://wisp5.wikispaces.com/file/view/wisp-5-1.PDF/549782692/wisp-5-1.PDF

http://www.silabs.com/documents/public/data-sheets/TS12011-12.pdf

```

```
Troubleshooting Resources

https://github.com/wisp/wisp5-hw/issues/2
```

```
Research Material

https://ben.ransford.org/papers/rfid15-wispcam.pdf

https://learn.sparkfun.com/tutorials/reducing-arduino-power-consumption

http://www.digikey.com/en/articles/techzone/2011/aug/low-voltage-dc-dc-converters-build-efficient-power-management-into-energy-harvesting-designs

http://www.digikey.com/en/articles/techzone/2014/mar/designing-a-coin-sized-solar-powered-gps-receiver

http://wisp.wikispaces.com/Home

http://wisp5.wikispaces.com/Getting+Started

http://www.digikey.com/en/articles/techzone/2011/dec/bluetooth-goes-ultra-low-power

https://www.dorkbotpdx.org/blog/paul/measuring_microamps_milliamps_at_3_mhz_bandwidth

http://www.es.ewi.tudelft.nl/msc-theses/2014-Huo.pdf

http://www.digikey.com/en/pdf/t/touchstone-semiconductor/unique-ultra-low-power-rf-wakeup-applications

http://ieeexplore.ieee.org/stamp/stamp.jsp?arnumber=5210945

http://digitalassets.lib.berkeley.edu/techreports/ucb/text/EECS-2008-59.pdf

https://support.impinj.com/hc/en-us/articles/202759138-Indy-R500-R1000-R2000-Development-Kit-Files
```

```
Parts Order Links

http://www.digikey.com/product-detail/en/antenova/M10478-A1/627-1052-1-ND/3993158

https://www.sparkfun.com/pages/wireless_guide

https://www.sparkfun.com/products/544
```


```
For Future Wiki Updates

https://developer.mbed.org/cookbook/SD-Card-File-System

https://learn.sparkfun.com/tutorials/9dof-sensor-stick-hookup-guide/all

https://learn.adafruit.com/adafruit-ultimate-gps/arduino-wiring
```

```
ALTERNATIVE WURX OPTIONS:

http://www.silabs.com/documents/public/data-sheets/TS12011-12.pdf
```

```
RedBear BLE Nano:

http://redbearlab.com/blenano

http://redbearlab.com/getting-started-nrf51822
```
