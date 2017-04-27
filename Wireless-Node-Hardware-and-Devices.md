## Devices Used in Prototype Design

[SD Card](Wireless-Node-Hardware-and-Devices#SD-Card)

### SD Card

> [Uses the SD Arduino Library](https://www.arduino.cc/en/reference/SD)

> [MicroSD Transflash BO](https://www.sparkfun.com/products/544)

The current data collection state acquires data from the integrated sensors and saves the data into a CSV format text file on the Mico SD card. Using the micro SD card meets the 2 week collection period, as well as allows for future design based on larger collection periods, or for network/reader down periods in which the data can't be collected for an extensive set of time.

The Transflash does not have a built in level shifter like other products, and therefore the power provided to the VCC pin should be pre-shifted to 3.3V. The connections for the prototype device are listed in the table below. When working with an arduino based board, the chipselect ping should be attached to a digital out pin. 

The device consumes less than 1mA of current while inactive, but should be left on during power down states. If the power to the SD card is removed during operation the device will suffer a fault and stop saving or reading data. In order to bring the system back online, the setup processes will need to be run again before accessing the device.

TRANSFLASH PIN | SAMD21 PIN | PIN SETTINGS
--- | --- | ---
CS | 10 | Digital Out
DI | 11 | MOSI
VCC | VCC | 3.3V
SCK | 13 | SPI CLK
GND | GND | GND
DO | 12 | MISO
CO | OPEN | NOT CONNECTED

***

## Acceleromter

> [LIS3DH Sparkfun Triple Axis Accelerometer Breakout](https://www.sparkfun.com/products/13963)

> [Acceleromter Arduino Library](https://github.com/sparkfun/SparkFun_LIS3DH_Arduino_Library)

The LIS3DH accelerometer provides enough sensitivity to allow for quick motion detection, as well as offers multiple analog out and interrupt pins, while still remaining I2C compatible. The LIS3DH is a triple axis acceleomter which outputs float values for the x, y, and z axis. 

Motion data is collected from the accelerometer and saved to the SD card. Motion data is used for state changes, and power saving by turning off the GPS during periods of inactivity. While the device does have interrupt, and analog out pins, all pins not listed below are left open.

LIS3DH PIN | SAMD21 PIN | PIN SETTINGS
--- | --- | ---
VCC | 4 | 3.3V GPIO Control
SDA | Top Board SDA Pin | I2C SDA
GND | GND | GND
SCL | Top Board SCL Pin | I2C SCL


***

## GPS
