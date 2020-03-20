## Devices Used in Prototype Design

[[doc/seniorDesignSpring17/wireless_sensor_node_final.pptx.jpg]]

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

> All pins not listed remain open.

***

## GPS

The Adafruit Ultimate GPS breakout provides both GPS, and a battery backed RTC. With a battery attached, the device has a shorter "warm" boot, as long as the device fixes at least once every 24-48 hours. The GPS draws significant power in comparison to the rest of the board(30-40mA), so the GPS is kept off as much as possible, but is rebooted once per day to fix. 

Options in the code exist to control the speed at which the device is deactivated both before, and after a fix is obtained. While the GPS is attempting a fix, the red LED light will blink once every couple of seconds. After obtaining a fix, the red LED will blink once per minute.

The GPS device is polled while the wireless sensor node is mobile, and the SAMD21 on board RTC is set using the GPS RTC so that the time will remain consistent even after the GPS has been disabled. Likewise, if power is disconnected from the device the GPS will continue to save the most recently detected location information. In order to improve the signal an active antenna can be attached to the available u.fl port on the top of the device.


GPS PIN | SAMD21 PIN | PIN SETTINGS
--- | --- | ---
Vin | Batt V+ | 3.3V
GND | 3904 Collector | GND
RX | 1/TX | Sercom1 TX
TX | 0/RX | Sercom1 RX

> All pins not listed remain open.


***

## Bluetooth Low Energy

The Adafruit Bluefruit device can connect to any BT 4.0 central capable device. The device must be able to act as the central, or master bluetooth device, as the BLE mobile device can only act as a peripheral. The switch on the bluefruit device can be placed in either position, as the board programming will control the mode of the device through the MOD pin. If the MOD pin is left open, the device must be placed into the UART mode.

The power to the device is controlled through the use of a NPN BJT transistor controlling the ground connection of the unit. Power is turned off to the device whenever the unit goes into sleep mode, except for immediately following a transmission state, in which the BLE device is left on through the first sleep state to allow for a clean disconnect from the reader side script.

According to the BT 4.0 standard, the unit should have a transmit distance of approximately 50 meters, and a transfer speed of 10kbps in real use. 

BLE PIN | SAMD21 PIN | PIN SETTINGS
--- | --- | ---
Vin | Batt V+ | 3.3V
GND | 3904 Collector | GND
RXI | 2 | Sercom2 TX
TXO | 5 | Sercom1 RX
MOD | 6 | Digital Out
CTS | GND | GND

> All pins not listed remain open.

***

## Alternate and Other Devices



### [LSM9DS1 Accelerometer](https://www.sparkfun.com/products/13944)

The LSM9DS1 is used on the spark fun 9dof sensor stick. This unit can be easily used as an alternate accelerometer. The current code for the LSM device has been written but commented out in the current lower power node ino file.

```
/* Used for LSM9DS1 9dof Device.
  motion.settings.device.commInterface = IMU_MODE_I2C;
  motion.settings.device.mAddress = LSM9DS1_M;
  motion.settings.device.agAddress = LSM9DS1_AG;
  
  // The above lines will only take effect AFTER calling
  // motion.begin(), which verifies communication with the IMU
  // and turns it on.
  //Serial.println("Initializing IMU.");
  if (!motion.begin())
  {
    SerialUSB.println("Failed to communicate with LSM9DS1.");
    SerialUSB.println("Double-check wiring.");
    SerialUSB.println("Default settings in this sketch will " \
                  "work for an out of the box LSM9DS1 " \
                  "Breakout, but may need to be modified " \
                  "if the board jumpers are.");
    while (1)
      ;
  }
    
    while ( !motion.accelAvailable() )
    {
      // To read from the accelerometer, first call the
      // readAccel() function. When it exits, it'll update the
      // ax, ay, and az variables with the most current data.
      Serial.println("Waiting for accelerometer reading.");
      Serial.println();
      delay(100);
    } 
    motion.readAccel();
    */
```

### [RedBear BLE Nano](http://redbearlab.com/blenano/)

The redbear BLE nano uses the mBed developer suite to program the device through an attachable USB programmer. The nano uses a nordic NRF chip. Some sample programs, and wiring instructions can be found at the red bear website. To program the device create an account or log into the mBed developer compiler, and then change the programming device to the redbear nano. The code can then be imported as normal into the mbed compiler website and programmed to the board.

### [3904 NPN BJT Datasheet](https://www.sparkfun.com/datasheets/Components/2N3904.pdf)

The NPN 3904 BJT's are used to control the power to the BLE and GPS devices. The devices draw too much current to be directly controlled from one of the MCU pins like the other devices, so must be connected to the 3.3v Vcc rail from the power source. In order to disable the devices, the 3904 is used to disconnect the ground pin of each device once activated by one of the MCU GPIO pins. Two of the 3904 devices are used, along with two 1k Ohm resistors to act as pull up resistors for the base connection.

### [Lattice FPGA](http://www.latticesemi.com/latticediamond)

Setup instructions for the lattice FPGA can be found at the link above. After downloading the package, the commands below may be helpful in getting the package installed and working from the rpm file.

```
sudo apt-get install alien dpkg-dev debhelper
```

To convert the .rpm to .deb format.
```
alien -k -v --scripts <diamond.rpm>
```

To install the .deb package using debian.
```
sudo dpkg -i <diamond.deb>
```

Once the system is installed, follow the licensing instruction to download and save the license file in the right location for the software to work on a free or trial basis. Due to time constraints, the lattice FPGA was not used beyond setup and running a handful of the example projects to get more familiar with the software suite.

***

## Pinouts and Schematics

[[doc/seniorDesignSpring17/block_diagram_clean.jpg]]



## Prototype Design
