### Field-Testing Sensors
Testing out a sensor in various situations is an important part of the design process. For a given physical situation, we must know what value to expect from our sensor. Field-testing sensors is a good way to figure out just what the relationship is between a physical phenomenon and the sensor's output signal, a voltage.

### Using a Raspberry Pi 2 to Field-Test Sensors
The Raspberry Pi 2 is a small, low-power computer with GPIO headers for connection to other devices. It can run off battery power, making it ideal for field-testing sensors. This wiki page will guide you through the process of setting up a Raspberry Pi 2 to field-test a sensor.
### Setting up the Sensors
First, the ADC must be connected to the Raspberry Pi 2's I2C bus. Raspberry Pi 2 pins are as in this image:
![Raspberry Pi 2 GPIO Header](https://www.element14.com/community/servlet/JiveServlet/previewBody/73950-102-4-309126/GPIO_Pi2.png)
First, set up the power rails of your breadboard. The ADC and the sensors to be used all operate on 5V, so we extend the Raspberry Pi 2's GPIO power availability. Connect GPIO pin #4 (5V) of the Raspberry Pi 2 to the positive rail of the breadboard and GPIO pin #6 (GND) to the negative rail. The sensors and ADC can now be powered. To finish setting up the ADC, make the following connections:

|Raspberry Pi 2 GPIO Pin |ADS 1115 Pin       |
|------------------------|-------------------|
|#4: DC Power 5V         |#8: V<sub>DD</sub> |
|#6: Ground              |#3: GND            |
|#3: SDA1, I<sup>2</sup>C|#9: SDA            |
|#5: SCL1, I<sup>2</sup>C|#10: SCL           |

The I<sup>2</sup>C ADC converter is now ready to sample data from analog sensors. In general, to sample sensor readings you must simply connect the analog output pin of the sensor to one of the four analog channels (A0-A3) of the ADS 1115. For example, the IR sensor is connect as follows:

|IR Sensor (SHRPS02996) Pin |Connected Pin              |
|---------------------------|---------------------------|
|#1: GND (red)              |RPi2: GPIO #6 (GND)        |
|#2: V<sub>CC</sub> (black) |RPi2: GPIO #4 (5V)         |
|#3: V<sub>CC</sub> (yellow)|RPi2: GPIO #4 (5V)         |
|#4: SDA (green)            |ADC: A<sub>IN</sub> (#4-#7)|
|#5: GND (blue)             |RPi2: GPIO #6 (GND)

### Setting Up I<sup>2</sup>C Sensors
The original RPi2 powered box also contained a number of sensors connected directly to the I<sup>2</sup>C bus. Sensors used included a UV sensor, humidity sensor, pressure sensor, and RGB sensor. Each of these sensors has a python library to support reading from it. These sensors have already been mounted to a perma-protoboard for ease of use. Although the sensors themselves operate on 3V or less, the Adafruit breakout boards include voltage regulation circuitry so that the sensors can be supplied power at 5V. In the VIP room, there is a protoboard that has 4 I<sup>2</sup>C sensor modules mounted and connected to the Raspberry Pi 2.

### Getting the Image onto the Raspberry Pi 2
Next, grab a copy of the OS to use on the Raspberry Pi 2 from ```configlab2.vip.gatech.edu``` under the ```/shares/vip/``` folder. If you are on Linux, copy this image to a micro-SD card with ```pv < /PATH/TO/RPI2/IMAGE > /PATH/TO/SD/CARD``` (sudo required). Insert the SD card into the slot on the Raspberry Pi 2,  connect the sensors, connect the RPi2 to a power source (battery or wall wart), and ensure it boots properly before moving on.
### Connecting to the Raspberry Pi 2
We communicate with the Raspberry Pi 2 over ethernet. This has been tested with a Raspberry Pi 2 and a computer connected to the same network switch, but should also work with a direct Ethernet connection between the Raspberry Pi 2 and a laptop. Log in using SSH (if on Windows, you can use PuTTY). The login information is as follows:

|Username|Password|
|--------|--------|
|pi      |reconfig|

To log in on Linux, you would do the following:
```
ssh pi@raspberrypi
```
To copy a file (such as the sensor data log) from the RPi2 to a computer with scp installed, do the following:
* From the Raspberry Pi 2:
```
scp /PATH/TO/FILE/TO/COPY USERNAME@DESTINATION_HOSTNAME:/PATH/TO/DESTINATION
```
* From the destination computer:
```
scp pi@raspberrypi:/PATH/TO/FILE/TO/COPY /PATH/TO/DESTINATION
```
One could also simply use a USB drive to move files to/from the Raspberry Pi 2.

When you are logged in to the Raspberry Pi 2, cd to the home folder and then enter ```sudo python read_sensors.py``` to start viewing sensor values and follow the prompts. Data is logged to a file in the root directory called ```sensor_data_log.txt```. The python script to read the sensors is just a starting point, so feel free to expand and improve upon what is already there. For example, JSON-formatted data packaging, individual sensor read functions, and conditional sensor reads are all features that can be added in.