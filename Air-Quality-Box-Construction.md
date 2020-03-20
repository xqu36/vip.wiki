# Introduction
This page details how to construct a box, the intention of the design and future improvements.

> [Air Quality Box Calibration](Air-Quality-Box-Calibration)

> [Air Quality Box Measurements](Air-Quality-Box-Measurements) 

> [Air Quality Box Research](Air-Quality-Box-Research)

### Design Constraints:
1. Design must be waterproof. Use silicon.
2. Design must minimize the humidity of the air flowing through the sensors to improve longevity. There is a particle filter, water trap, and water filter.
3. The bottom of the case is velcro allowing for swapping sensors or adding new components.
4. The pump must be placed downstream (the air should hit the filters, sensors, then pump).
5. Particle filter is placed outside the box to allow for quick swaps. The particle filter will be the first one to become jammed because it is the first filtering element.
6. Every 6.5 seconds the box will send out a serial message in the following format: Celsius [tab] humidity [tab] NO2 WE [tab] NO2 AUX [tab] NO2/O3 WE [tab] NO2/O3 AUX [new line]
7. The temp and pressure sensor is located outside the air flow. The temperature reading is fairly accurate because of how quickly air adjusts to the surrounding temperature. 
8. As of now, there is a SD data card on each box. This element should be disabled before deployment, but it is useful for calibration (ex. supplying the box with +12V, letting it run wherever, and retrieving it later.)
9. As of now with all of the elements assembled together the air flow rate is .5L/min
10. The power source for each sensor is **decoupled with a 10nF and 100nF caps close to the molex.**

# Parts:

1. [Pump kit AND fittings filter tubing kit (same link)](https://www.co2meter.com/products/gas-sensor-micro-pump)

2. [AlphaSense B4 series NO2 sensor WITH ISB](http://www.alphasense.com/index.php/products/nitrogen-dioxide-2/)

3. [AlphaSense B4 series OX sensor WITH ISB](http://www.alphasense.com/index.php/products/ozone-2/)

4. [Arduino Nano](https://www.arduino.cc/en/Main/arduinoBoardNano)

5. [Adafruit ADS1115 16-bit ADC](https://www.adafruit.com/product/1085?gclid=Cj0KEQjwoqvIBRD6ls6og8qB77YBEiQAcqqHe0FbLOKZkg2DVM45kdwmYndPbe--AimYlwXgO7VPjf8aAkk-8P8HAQ)

6. [Adafruit BMP180 Temp/Pressure sensor](https://www.adafruit.com/product/1603)

7. [Adafruit microSD Card Reader](https://www.adafruit.com/product/254)

# Wiring:

## Circuit:

Power to the sensors comes from an AC-DC power supply that has an RJ45 connector attached to the DC side. It is then connected to the outside of the enclosure through an Ethernet port. There is another RJ45 cable that runs inside the node that provides power to the Arduino, which in turn provides power to the sensors and devices. Remember to have a common ground between all the devices!

| Power Supply | Arduino |
| ------------ | ------- |
| 12V          | Vin     |
| GND          | GND     |

### NO2 sensor:

| NO2 Sensor | ADS1115 | Arduino |
| ---------- | ------- | ------- |
| Red        |         | 5V      |
| Black      |         | GND     |
| Orange     | A0      |         |
| Green      |         | GND     |
| Yellow     | A1      |         |
| Brown      |         | GND     |

### OX sensor:

| OX Sensor | ADS1115 | Arduino |
| --------- | ------- | ------- |
| Red       |         | 5V      |
| Black     |         | GND     |
| Orange    | A2      |         |
| Green     |         | GND     |
| Yellow    | A3      |         |
| Brown     |         | GND     |

### microSD card reader:

| microSD Reader | Arduino |
| -------------- | ------- |
| 5V             | 5V      |
| GND            | GND     |
| CS             | D4      |
| DI             | D11     | 
| DO             | D12     | 
| CLK            | D13     |

### ADS 1115 16-Bit ADC:

| ADS1115 | Arduino |
| ------- | ------- |
| VDD     | 5V      |
| GND     | GND     |
| SCL     | A5      |
| SDA     | A4      | 

### BMP180 Temp/Pressure:

| BMP180 | Arduino |
| ------ | ------- |
| Vin    | 5V      |
| GND    | GND     |
| SCL    | A5      |
| SDA    | A4      | 

## Communication to Main Node (FPGA):

solid orange = +12V

striped orange = GND

solid blue = RX (9600 baud)

striped green = TX (9600 baud)


![](Air_Quality_Sensor_Suite/Enclosure/maybox.jpg)

![](Air_Quality_Sensor_Suite/Enclosure/cap.JPG)

### Improvements

Originally, a temperature and pressure sensor was inserted in the flow of air through the box as depicted in the image below:

![](Air_Quality_Sensor_Suite/Enclosure/airbox.JPG)

The problem with this was that it was difficult to make the wiring completely leak free. The wiring was necessary to communicate with the in-tube temp/pressure sensor. This can be done by using a rj45 connector similar to the one already existing on the main box.