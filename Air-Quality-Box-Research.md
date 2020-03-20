![](Air_Quality_Sensor_Suite/china-pollution-web.jpg)

# Introduction

This page is intended to be updated frequently to provide a running record of research into the air quality sensors. 

> [Air Quality Box Calibration](Air-Quality-Box-Calibration)

> [Air Quality Box Construction](Air-Quality-Box-Construction)

> [Air Quality Box Measurements](Air-Quality-Box-Measurements) 

The sensor suite should be able to detect the following items (gasses / particulate matter)

[World Air Quality Index Project](http://aqicn.org/sensor/)

1. PM2.5 and PM10 - Particulate Matter
2. O3 - Ozone
3. NO2 - Nitrogen Dioxide
4. CO - Carbon Monoxide
5. CO2 - Carbon Dioxide
6. S02 - Sulfur Dioxide

## Particulate Matter

![](Air_Quality_Sensor_Suite/Particulant/PM_photo.png)

### Options

Recommendation: [OPC-N2 Particle Monitor from AlphaSense](http://www.alphasense.com/WEB1213/wp-content/uploads/2016/11/OPC-N2.pdf) : [User Manual](http://staging1.unep.org/uneplive/media/docs/air_quality/aqm_document_v1/Blue%20Print/Components/Microcomputer%20and%20sensors/B.%20Dust%20Sensor%20Specifications/B.1%20Alphasense%20OPC%20N1/072-0300%20OPC-N2%20manual%20issue%203.pdf)

This particle monitor is especially useful because there are no user adjustable parts. It is calibrated once at the AlphaSense labs, sealed and sent off. It is one of the most expensive sensors (most recent estimate of $380) not because of the technology used but because of AlphaSense's calibration. From The World Air Quality Project:

>The Alpha Sense OPCN2 is expensive, and the the price you pay is for the traceable calibration (done using Polystyrene Spherical Latex Particles). Otherwise, from a technology side, it does not include anything better than what the $20 sensors can do, except from an IC. 

Because we are looking to put something out quickly, we should use this sensor. **In the future, however, we should look into more inexpensive options and calibrating the equipment in house.** This will be important once we start launching sensor boxes on a grand scale.

This sensor is able to withstand humidity ranges up to 95% and temperatures up to 122 degrees. The device will become less accurate over time with dust buildup but less so than other devices according to the user manual (the user manual specifies over one year without maintenance but does not specify the conditions the sensor was in)

Unlike other particle sensors, we will not have to replace the fan pump filter.

### How

From the user manual:

>If a SD card is found, the OPC will check for a USB connection. The OPC-N2 comes equipped with a micro USB port.

>If a USB connection is found the device will switch to “USB mode”. This makes the OPC-N2 behave like an external storage device (pen-drive) until the USB is disconnected.

>If a USB connection is not found then it will check for the SPI master connection (SCLK). The OPC will wait up to 60 seconds for an SPI connection to be established.

>If an SPI connection is not found the OPC-N2 will switch to “SD card mode”, This will create a new file on the SD card (.csv format) and continue to log data. A new data file will be created every 24 hrs. When in SD card mode the SPI is still active, if SPI command “SPIShutDownDAC” (0x03) is sent, the OPC will close the current SD card log file and exit SD card mode.

This sensor has a 16GB micro SD card built in (not accessible from the outside). There is also an external SD card reader.

A [Python Library](https://github.com/dhhagan/py-opc) for communicating with this device has been made for the raspberry pi with complete documentation [here](http://py-opc.readthedocs.io/en/latest/). There are two options for connecting the sensor to the Zedboard:

1. GPIO pins using the [py-spidev](https://github.com/doceme/py-spidev) library.
2. USB using the [pyusbiss](https://github.com/DancingQuanta/pyusbiss) library.

It is recommended that we first connect this sensor to AlphaSense's supplied Windows 8 program. An SPI to USB adapter should be included in the package. Instructions can be found in the [User Manual](http://staging1.unep.org/uneplive/media/docs/air_quality/aqm_document_v1/Blue%20Print/Components/Microcomputer%20and%20sensors/B.%20Dust%20Sensor%20Specifications/B.1%20Alphasense%20OPC%20N1/072-0300%20OPC-N2%20manual%20issue%203.pdf).

## Ozone

![](Air_Quality_Sensor_Suite/Ozone/Picture1.png)

### Options

Recommendation: [Sensortech Mics 2614](http://microcontrollershop.com/product_info.php?products_id=6791)

1. Survives harsh environments (up to 95% humidity and up to 158 degrees)
2. Compact design
3. Inexpensive (only $8)

This part only requires two resistors to get running

Other Option: [AlphaSense OX-B431](http://www.alphasense.com/WEB1213/wp-content/uploads/2016/04/OX-B431.pdf)

1. up to 90% humidity and 122 degrees
2. easy to set up if we buy the integrated chip meant for this sensor.
3. _senses ozone + nitrogen dioxide._ If we go with this, we need a dedicated nitrogen dioxide sensor. reading - nitrogen dioxide = ozone in atmosphere 

If we go with this option we would need to order an additional chip to support the sensor. There are different chips so we would need to specify which one we need. More information can be found [here](http://www.alphasense.com/WEB1213/wp-content/uploads/2016/10/ISB.pdf)

### How

[public lab link](https://publiclab.org/notes/filimon_k/12-14-2015/mics-2614-ozone-sensor-schematic)

This is a resistive sensor. The circuit used is below:

![](Air_Quality_Sensor_Suite/Ozone/circuit.png)

![](Air_Quality_Sensor_Suite/Ozone/Picture2.png)

There are two circuits going on 1) heating element and 2) measurement circuit. The output from this will be an analog value: "VS". To calculate the resistance of the circuit we will use this equation:

>RS = (RL /(VCC - VS)) x VS

with filled in values this becomes

>RS = (820 /(5 - VS)) X VS

From here, to calculate the ppb of O3 in the atmosphere, refer to the following graph:

![](Air_Quality_Sensor_Suite/Ozone/graph.png)

Notice that the y axis references R100ppb. When calibrating the sensor, measure RS when the sensor is exposed to air with ~100ppb O3 in the environment. Note being exposed to 100ppb O3 is detrimental to the lungs.

## Nitrogen Dioxide

![](Air_Quality_Sensor_Suite/Nitrogen_Dioxide/photo1.png)

### About

Nitrogen dioxide (NO2) is a highly reactive toxic gas with a reddish-brown color. It forms from ground-level emissions such as from the burning of fossil fuels from vehicles, power plants, industrial sources, and lawn equipment. Specifically, NO2 is formed from the reaction of nitric oxide (NO) with ozone (O3). NO and NO2 together are referred to as nitrogen oxides (NOx) and contribute to environmental issues like acid rain, ozone depletion, and crop degradation. Short-term exposures to high concentrations of NO2 can cause respiratory effects such as airway inflammation and increased respiratory symptoms in people with asthma. 

NO2 levels are higher in heavy traffic or on major freeways. Additionally, on average, NO2 concentrations are higher during the night when O3 reacts with volatile organic compounds. When a light source is present, NO2 reacts with oxygen (O2) to form O3 and NO; thus NO2 levels are generally lower during the day. 

### Options

Quick Setup: [AlphaSense NO2-B43F](http://www.alphasense.com/WEB1213/wp-content/uploads/2016/07/NO2-B43F.pdf)

1. up to 90% humidity and 122 degrees
2. easy to set up if we buy the integrated chip meant for this sensor.

If we go with this option we would need to order an additional chip to support the sensor. There are different chips so we would need to specify which one we need. More information can be found [here](http://www.alphasense.com/WEB1213/wp-content/uploads/2016/10/ISB.pdf)

Inexpensive Option: [City Tech](http://www.citytech.com/index.html) - [A3OZ EnviroceL](http://www.citytech.com/PDF-Datasheets/a3oz.pdf)

1. Life expectancy is 2 years.
2. Up to 90% humidity and 122 degrees
3. _Measures Ozone + Nitrogen Dioxide_ (Nitrogen Dioxide = full reading - Ozone)

This sensor senses both Nitrogen Dioxide and Ozone. If we want just Nitrogen Dioxide count, we would have to subtract the ozone count provided from another sensor.

### How

![](Air_Quality_Sensor_Suite/ISB/pic1.png)

![](Air_Quality_Sensor_Suite/ISB/pic2.png)

This circuit will be supported by AlphaSense's Individual Sensor Board (ISB). This board does DSP on the output of the actual sensor and isolates the signals corresponding to the gas we are looking to measure.

The output of this devise is two voltages. One voltage output from the working electrode and another from the auxiliary electrode. The idea is that the baseline (zero current) can fluctuate significantly enough to be a problem when measuring such low concentrations of gas. To make up for this, AlphaSense included two electrodes with one exposed to the environment and the other sealed off. The difference between the working electrode voltage and the auxiliary voltage is the actual reading from the device. More information can be found [here](http://staging1.unep.org/uneplive/media/docs/air_quality/aqm_document_v1/Blue%20Print/Components/Microcomputer%20and%20sensors/C.%20Gas%20Sensors%20Specifications/C.3%20Application%20Notes/Alphasense%20Application%20Note.pdf). Make sure to look in  the conclusion section.

From this final output current (Vworking - Vaux), the concentration of gas can be found by referencing the table in the sensor's data sheet.

## Carbon Monoxide

![](Air_Quality_Sensor_Suite/Carbon_Monoxide/photo1.png)

### Options

Quick Setup: [AlphaSense CO-B4](http://www.alphasense.com/WEB1213/wp-content/uploads/2015/04/COB41.pdf)

If we go with this option we would need to order an additional chip to support the sensor. There are different chips so we would need to specify which one we need. More information can be found [here](http://www.alphasense.com/WEB1213/wp-content/uploads/2016/10/ISB.pdf)

Inexpensive Option: [City Tech A3CO EnviroceL](http://www.citytech.com/PDF-Datasheets/a3co.pdf)

1. Life expectancy is 2 years.
2. Up to 90% humidity and 122 degrees

### How

see Nitrogen Dioxide's how section (above)


## Carbon Dioxide

![](Air_Quality_Sensor_Suite/Carbon_Dioxide/photo1.jpg)

### Options

Recommendation: [CO2Meter's K-33 ELG CO2 Data Logger Sensor](http://www.co2meter.com/products/k-33-elg-co2-sensor-development-kit) with [CO2Meter's Sensor Pump Kit](http://www.co2meter.com/collections/co2-sensors/products/gas-sensor-micro-pump)

1. Can reach 100% humidity
2. Includes a humidity sensor and temperature sensor
3. Sensor is specifically meant for measuring CO2 in the environment (up to 1% CO2)
4. Data logging can be turned off
5. Described as "basically maintenance free"
6. I2C and Uart
7. Good documentation

In the future, if this works out, we should just buy the [K-33 ELG CO2 Data Logger Sensor](http://www.co2meter.com/collections/co2-sensors/products/k33-environmental-logger-co2-sensor) without the development kit as we will already have one.

### How

![](Air_Quality_Sensor_Suite/Carbon_Dioxide/photo2.jpg)

This sensor can be accessed via C02 meter's provided [software](http://www.co2meter.com/pages/downloads). In addition to this there are three ways to access readings.

1. Jumper (set AnIn1 high) - wakes up, takes a reading, sleeps, repeats

2. Commands "Force start measurement" and “Force Stop Measurements” - commands sent via I2C or UART

3. Command “Single measurement” - command sent via I2C or UART

To calibrate the sensor, provide power to the connections labeled zero calibration below at 0ppm C02 for 10 sec (G0 and Din2). Then, power the pins labeled background calibration at 400ppm (G0 and Din1).

![](Air_Quality_Sensor_Suite/Carbon_Dioxide/schematic1.png)

To take readings, connect to I2C lines:

![](Air_Quality_Sensor_Suite/Carbon_Dioxide/schematic2.png)

_IMPORTANT: This sensor takes 6V to run while we only have 3.3V, 5V and 12V available on the box. A buck regulator [such as this one](http://www.lightinthebox.com/12v-to-6v-dc-dc-buck-converter-step-down-module-power-supply-voltage-regulator_p4526254.html?currency=USD&litb_from=paid_adwords_shopping&utm_source=google_shopping&utm_medium=cpc&adword_mt=&adword_ct=153419675906&adword_kw=&adword_pos=1o1&adword_pl=&adword_net=g&adword_tar=&adw_src_id=2141113852_686948127_36907763273_pla-256324560386&gclid=CjwKEAiAkuLDBRCRguCgvITww0YSJAAHrpf-QUG8j0dQ4pkfVAIUe11ZKLzFbF562h971d01K8sKxhoCLtnw_wcB) may be necessary_

_IMPORTANT: I2C communication at 3.3V_

## Sulfur Dioxide

All of the Sulfur Dioxide sensors are for ranges much greater than what we expect (only considered harmful at .075ppm). The closest range found was 0 - 100 ppm sensitivity.

# Enclosure

![](Air_Quality_Sensor_Suite/Enclosure/airbox.JPG)

![](Air_Quality_Sensor_Suite/Enclosure/cap.JPG)

The overall goal of the enclosure is to house the electronics in a waterproof environment while creating tubes for which air can pass and be tested. There will be two tube systems in the final design: 1) gas testing and 2) particulate size testing. 

**_The biggest concern of this box is keeping the tubes free of water build up OPTIONS:_**

1) The air pump we ordered from CO2Meter.com comes with a hydrophobic filter and water trap.

2) [Naflon Tubing](http://www.co2meter.com/collections/co2-sensors/products/nafion-gas-sample-drying-tubing) might prove to be a useful way of keeping humidity from reaching the sensors and staying in our box.

3) The intake and exhaust should be placed on the bottom of the exclosure to prevent raindrops from entering.

[YH-080604 YH Series Hinged Waterproof NEMA Electrical Enclosures](https://www.polycase.com/yh-080604) from Polycase

We currently have these in stock and it is large enough to hold all of the sensors and their support circuits. It will be constructed like the Beef box but will included a wind tube powered by a small DC motor. The circuits will be mounted onto a base board which we cut just like the Beef box.

[Data Sheet](Air_Quality_Sensor_Suite/Enclosure/lbsmanual.pdf)

## Metal Base

![](Air_Quality_Sensor_Suite/Enclosure/LBS.png)


# Maintenance

## Sensor Sensitivity

Each sensor's sensitivity drifts downward overtime, about 0.5%-2% per month, reducing the accuracy and precision of the readings. Calibrating the sensors periodically is important so that they can re-establish a reference point (usually 1ppm at a specific resistance) and give correct results. The following table lists out the sensors' sensitivity drifts:

| Sensor | Zero Drift    | Sensitivity Drift | Operating Life |
| ------ | ------------- | ----------------- | -------------- |
| CO     | < +/- 100 ppb | < 10%/yr          | > 36 months    |
| NO2    | 0 to 20 ppb   | -20% to -40%/yr   | > 24 months    |
| O3     | 0 to 20 ppb   | < -20% to -40%/yr | > 24 months    |

The suggested recalibration period for these sensors is one year. 

Definitions:
- Zero Drift: ppb equivalent change per year in lab air
- Sensitivity Drift: % change per year in lab air
- Operating Life: months until 50% original signal 

## Sensor Operating Life

To prolong the operating life of the sensors, the following key environment specifications are recommended for each sensor:

| Sensor | Temperature Range | Pressure Range | Humidity Range | Storage Period   |
| ------ | ----------------- | -------------- | -------------- | ---------------- |
| CO     | -30 to 50ºC       | 80 to 120 kPa  | 15 to 90 % rh  | 6 months @ 3-20ºC|
| NO2    | -30 to 40ºC       | 80 to 120 kPa  | 15 to 85 % rh  | 6 months @ 3-20ºC|
| O3     | -30 to 40ºC       | 80 to 120 kPa  | 15 to 85 % rh  | 6 months @ 3-20ºC|
| PM     | -10 to 50ºC       |        -       | 0 to 99 % rh   |         -        |