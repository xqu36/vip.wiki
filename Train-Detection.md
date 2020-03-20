# Table of Contents

1. [Overview](#overview)
    1.  [Alpha Prototype](#alpha-prototype)
    2.  [Beta Prototype](#beta-prototype)
        1.  [Construction](#construction)
        2.  [Logging and Graphing the Data](#logging-and-graphing-the-data) 
        3.  [48 Hour Test](#48-hour-test)  
2. [Setting up PI](#setting-up-pi)
    1. [Device Assignment](#device-assignment)
3. [Enabling the FONA](#enabling-the-fona)
4. [Setting up the ADC](#setting-up-the-adc)
5. [Camera](#camera)
6. [Temperature/Humidity](#temperature-and-humidity)
7. [Accelerometer](#accelerometer)
8. [Vibration Sensors](#vibration-sensors)
9. [Microphone](#microphone)
    1.  [Audio Privacy](#audio-privacy)
10. [Distance Sensors](#distance-sensors)
11. [RGB LED](#rgb-led)
12. [Real Time Clock](#real-time-clock)
13. [Connection to AQ Node](#connection-to-aq-node)
14. [Communication With the Server](#communication-with-the-server)
15. [Relevant Issues](#relevant-issues)

# Overview
<p align="center">
  <img src="https://github.gatech.edu/llerner3/vip/wiki/images/trainDetection/techcities.jpg">
</p>

The city of Decatur has requested that we build nodes capable of detecting when trains pass through the city as well as the detection of atmospheric chlorine. This page aims to detail the processes the team took on this issue. We are currently using raspberry pi's to develop the basis for the project. For some references to older work using pi's refer to [this page](https://github.gatech.edu/llerner3/vip/wiki/getting_started_testing_sensors). 

The train track in Decatur is a CSX line that runs at a variable time. The goal is to produce a detection node that can sense the trains before they come into the city and relay this information in a useful manner. The most widely used methods to detect if a train is on a given track involve physical interaction with the rails, however this is not available to us. With this in mind, the team considered many sensors and decided that the following are the most useful for this application:

* Sonar
* Lidar
* Microphone
* Vibration 
* Camera
* Laser

At the Decatur sites we are planning to place the nodes, there will not be an internet connection provided. This required us to enable a mobile data connection from a [FONA](3G-Integration). 

To work remotely with a raspberry pi in the lab, you need to have the pi connected to the Ethernet switch on the wall. This will enable you to ssh into the configlab machine and from there ssh into the raspberry pi. The commands to do so are:

```
ssh <username>@configlab2.vip.gatech.edu
ssh pi@raspberrypi.local
```
The password should either be raspberry or general design. 

The latest code for this project is located [here](https://github.gatech.edu/llerner3/vip/tree/VIP_Spring2017/TrainDetecton).

## Alpha Prototype

<img src = "https://github.gatech.edu/storage/user/5026/files/d8065582-2563-11e7-8ce4-31be249fb592">

Due to the variable nature of the train schedule in Decatur, and the need for audio data of a train event, we built a node to record audio data over the course of a day at the Decatur location for future analysis. The node is powered by the 12v waterproof PSU and has a 5v Buck Converter to power a USB hub, which powers the PI and FONA. Aside from the raspberry pi, there is a FONA for a potential (yet currently unused) data connection, and a waterproof mic to continuously record data. The pi has a script to record audio using the mic for a user specified amount of time. An example to run it is:

```
./record_audio.py 3600 #Records audio for one hour
```

The bash script is:

```
FILENAME=$(date +"%Y%m%d_%H%M")

#record with sudo since arecord seems to want root privledges

sudo arecord -f dat -D plughw:0,0 -d $1 ./record/${FILENAME}.wav
[ $? -eq 0 ] || exit $?
```
In order not the generate large files, there is a cronjob to run the script every hour. To setup a cronjob (in this case hourly), create a .txt file with the syntax:

```bash
0 * * * * ~/record_audio.sh 3559
```

Save this in a location as crontab.txt. To schedule the job use:

```bash
crontab crontab.txt
```
This command should give you no feedback if successful. To check the schedule run:
```bash
crontab -l

#pi@raspberrypi:~/record $ crontab -l
#0 * * * * ~/record_audio.sh 3559
```
To remove a job:
```bash
crontab -r
```
Each file is around 650,000 KB or .675 GB. With the SD card having 19.4 GB free, this should give us approximately 29-30 hours of recording.  

# Beta Prototype
<p align="center">
  <hr>
  <img src="https://github.gatech.edu/llerner3/vip/wiki/images/trainDetection/blockDiagram.jpg">
  <hr>
  <img src="https://github.gatech.edu/llerner3/vip/wiki/images/trainDetection/20170608_153601.jpg">
  <hr>
  <img src="https://github.gatech.edu/llerner3/vip/wiki/images/trainDetection/diagram.png">
  <hr>
</p>

Continuing train node development in summer 2017, we have decided to build a new prototype. The alpha box never got deployed and instead is a backup if needed. 

The Beta Box™ contains:

* RPI 3
* Arduino Nano
* Power Stuff (waterproof 12v PSU and 5v Buck Converter)
* Fona 808 (connected via usb to serial cable/breakout)
* ADS1115 ADC
* Lidar-Lite v3
* Waterproof Sonar
* AM2315 Temperature and Humidity sensor (internal)
* MMA8451Q Accelerometer 
* Waterproof mic + USB hookup

All of the scripts, libraries, and security certificates are located in /usr/. For more information see Communicating with the Server at the end of the page. 

Upon boot there is a cronjob to start the [TrainSensors.py](https://github.gatech.edu/llerner3/vip/blob/VIP_Spring2017/TrainDetecton/TrainSensors.py) script. To set this up as a cronjob, make a textfile called cronjob.txt.

```bash
sudo nano cronjob.txt

# and enter...

@reboot sleep 60 && /usr/bin/python3 /usr/train/TrainSensors.py >> /usr/train/log.txt 2>&1
```
This tells the PI that upon boot it should wait 1 minute and then run the command 
```bash
sudo python3 TrainSensors.py >> log.txt 2>&1
```

The first part runs the Train sensor control script. The second logs all messages and errors to a file called log.txt that is located in /usr/train. Please note the use of absolute file paths. If there are any relative file paths in the cronjob it will cause an error. The files to run also have to be places in /usr/ or some other permanent location. Putting them in /home/pi will cause an error as it has not been mounted at boot. 

#### Cronjob
To actually get the cronjob to run (**Note for sudo cronjob use instructions at end of this section**), type the following:

```bash
crontab cronjob.txt
``` 
If everything is correct, there should be no message as output. To check that you have a cronjob scheduled:

```bash
crontab -l
```
To remove a cronjob:
```bash
crontab -r
```
After the pi reboots, if you want to check if the script has been run correctly you can navigate to the log.txt file and cat the output to the terminal or use:
```bash
pgrep -af python
```
If the task is scheduled you will see
```bash
pi@raspberrypi:~$ pgrep -af python3
583 /bin/sh -c sleep 60 && /usr/bin/python3 /usr/train/TrainSensors.py >> /usr/train/log.txt 2>&1

# if running you will see...

pi@raspberrypi:~$ pgrep -af python3
583 /bin/sh -c sleep 60 && /usr/bin/python3 /usr/train/TrainSensors.py >> /usr/train/log.txt 2>&1
884 /usr/bin/python3 /usr/train/TrainSensors.py
```
#### Sudo Cronjob

To get a cronjob to run as sudo (needed to save wav files in /usr/train/wav) you need to enter:

```bash
sudo crontab -e

# then...

@reboot sleep 60 && /usr/bin/python3 /usr/train/TrainSensors.py >> /usr/train/log.txt 2>&1
```
Note that there are multiple crontabs with multiple permissions. To check the sudo crontab or remove a job you have to put sudo in front of all the commands, otherwise you are interacting with your user crontab. 

#### Beta Box Poster

Here is a poster produced for the work that was done in the summer of 2017.

> [Train Poster](https://github.gatech.edu/llerner3/vip/wiki/images/trainDetection/Train_Poster_edited.pptx)

## Construction

For information on general construction of a node, please refer to the following:

* [First Node](https://github.gatech.edu/llerner3/vip/wiki/General-Design-Sensor-Node)
* [Aux Box](https://github.gatech.edu/llerner3/vip/wiki/%5BV1.0%5D-I2C-Sensors)
* [Current Node](https://github.gatech.edu/llerner3/vip/wiki/%5Bv1.0%5D-Deployment-Enclosure)
* [Power Circuit](https://github.gatech.edu/llerner3/vip/wiki/%5Bv1.0%5D-Power-Circuit-and-Arduino-Controls)

After reading the previous documents, there is not too much to add in the case of the main train node. The power circuit is the same as in all of the previous builds, with the exception of a .1uF, 1uF, and 10uF capacitors to try and filter the incoming +12v power to the microphone. Hopefully, this will provide a better quality of recording. Things mounted/connected to the outside are: 1 PSU, 5 cable glands, 1 waterproof Ethernet connector, 1 waterproof USB connector, and one vent. The only thing different from previous builds is the connection to the aux box. Items specific for this connection are:

* 2 x [Waterproof Cables](https://www.adafruit.com/product/744) 
* 1 x [C Bracket Set](http://www.robotshop.com/en/lynxmotion-servo-bracket-asb-09.html)
* 1 x [L Bracket](http://www.robotshop.com/en/aluminum-l-connector-bracket-asb-06.html?product-code=RB-Lyn-83)
* Various washers, bolts and nuts that are laying around. 

For the aux box mounting, drill and connect a regular NEMA cable gland per the instructions above, and either 2 more cable glands for the waterproof cables or a waterproof Ethernet connector. Put a washer on a longish bolt and place it through the cable gland. Then put the C-bracket on the bolt from the outside and attach it with another washer and a bolt. Pictures of this connection are below. 

<p align="center">
  <hr>
  <img src = "https://github.gatech.edu/llerner3/vip/wiki/images/trainDetection/20170615_123101.jpg">
  <hr>
  <img src="https://github.gatech.edu/llerner3/vip/wiki/images/trainDetection/bracket.jpg">
  <hr>
  <img src="https://github.gatech.edu/llerner3/vip/wiki/images/trainDetection/bracket1.jpg">
  <hr>
</p>

To construct the AUX box, we are using a Bud industries 4x, 12, 13 box that is ~3.5" x 4.5" x 2.5". Drill 2 cable glands into the back of the box approximately 1 inch from each side, apply the silicone sealant, and attach the cable glands. Attach the L-bracket to the lip of the box with an appropriately sized bolt and nut. Now take the cover of the case and drill a hole for the ultrasonic sensor ~1" in diameter, apply a generous amount of sealant, and allow it to dry overnight.

The LIDAR is mounted to the inside of the box via a Velcro strip. A protoboard is used to bring power, GND, and a control pin out to the RGB led, which is secured in place with a small piece of electrical tape. Almost all connections use solder-less connectors to ensure a modular design and ability to add or take away components. 

Although the LIDAR is mounted on the inside of the box, the clear cover should not interfere with the measurement readings. The wavelength of the LIDAR unit is 905nm and Acrylic should transmit wavelengths up to 2,800nm. 
 
## Logging and Graphing the Data

Normally, we would only report data via the connection with the server. However for the Beta prototype we needed more information in a different format. In the main [train control script](https://github.gatech.edu/llerner3/vip/blob/VIP_Spring2017/TrainDetecton/TrainSensors.py) there is a variable called TURN_DATA_LOG_ON. Setting this value to true, will output the individual sensor data (ultrasonic, lidar, temperature, accelerometer, and mic) in CSV format to /usr/logs. [Here](https://www.raspberrypi.org/learning/astro-pi-flight-data-analysis/graphing/) is a very similar example of what we are doing. Here is an example output

```
# Timestamp,<sensor>_flag,<sensor reading> ... 
2017-06-15 09:26:43,True,1984.4109724858279
2017-06-15 09:26:46,True,1984.6565439711126
2017-06-15 09:26:49,True,1983.6234941206567
2017-06-15 09:26:52,True,1983.5977704032266
```

Using these outputted logs should allow you to easily graph the output data. In the TrainDetection folder of the code base, there is a script called [graphLogs.py](https://github.gatech.edu/llerner3/vip/blob/VIP_Spring2017/TrainDetecton/sensorScripts/graphLogsPi.py) that will take the data from the sensors and generate graphs for you. Run the script in the same folder as the log files (on the PI) and it should output graphs of the data. Use WinSCP to transfer the images to your computer. 

[[/images/trainDetection/ultrasonicLidar.png]]


[[/images/trainDetection/decibels.png]]

## 48 Hour Test

At the end of the Summer, we got approval from the city of Decatur to test the Beta Box™. It was installed at the back of the Kimball House for 48 hours. Unfortunately, there was no RTC in the unit, nor a internet connection, so the date and times were off on the logs. However the node was installed at ~11:00 AM on 7/25/2017 and picked up at ~10:00 AM on 7/27/2017. 

<p align="center">
  <img src = "https://github.gatech.edu/llerner3/vip/wiki/images/general_design/trainDetection/train_setup.jpg">
</p>

You can find the sensor logs of the test available by cloning the wiki and looking at 
 /vip.wiki/doc/general_design/trainDocsAndAudio/48hrtest.zip. The audio data captured from the test is located in /usr/train on the test node. 

From the test we have determined a variety changes that should be made in future iterations. First, the audio detection code was changed to make it a windowed moving average capturing the last 25 audio RMS values. The accelerometer proved to be the best sensor at detection of a train event and correspondingly, the parameters of detection were updated based on the test results. Every spike in the below graph, with the exception of the very first, was a train event. 

[[/images/general_design/trainDetection/accel_test.png]]

The beginning audio files corresponding to each of the train events were:

1. 4:30:15
2. 6:50:55
3. 10:40:38
4. 16:48:31
5. 3:40:25
6. 9:00:09 

For ease of determining a train passage during testing, it would be helpful for a camera to be added to the design. Additionally, the adafruit vibration sensors proved to be ineffective with the current design. They either need to be tested in the aux box with the distance sensors or removed from the design. The distance sensors also gave anomalous results during the test. This is most likely due to the angle of the aux box during the test, an incorrect measurement of the distance to the train tracks, or the moving average implementation. Here are the results of the distance sensors during the test.

[[/images/general_design/trainDetection/lidar_us_test.png]]

Graphs for all of the sensors can be generated by downloading the sensor logs and running the graphingLogs.py script. 

# Setting up PI

The RPI is running off of a raspbian image that can be found [here](https://www.raspberrypi.org/downloads/raspbian/). The official raspberry pi page has instructions on how to set-up the SD card as well. Future iterations should focus on using raspian lite.

When getting a new RPI to work with it is important that you do not forget to enable i2c, serial, ssh, etc. Also it is important to put the pi operating in headless mode. All of this can be done under:

```bash
sudo raspi-config
``` 
Please note that the current hardware and control script only work with python3. 

# Device Assignment

One issue with using USB devices with the raspberry pi, is that they are assigned their /dev/ttyUSBx number in the order they are recognized. This creates issues where they can be assigned different ID's on boot. In order to get a persistent name for these USB devices we need to set up a udev rule for these. The following [link](https://www.element14.com/community/community/design-challenges/sci-fi-your-pi/blog/2015/07/15/persistent-names-for-usb-devices) gives the instructions on how to accomplish this. I followed these instructions, but at the end my udev rules were.

```
KERNEL=="1-1.3", SUBSYSTEMS=="usb", SYMLINK+="nano"
KERNEL=="1-1.4", SUBSYSTEMS=="usb", SYMLINK+="fona"
KERNEL=="1-1.5", SUBSYSTEMS=="usb", SYMLINK+="airquality"
```
In our python control script, that means that they can be accessed via:

```
/dev/fona
/dev/nano
/dev/airquality
```
But, this also means that we are assigning aliases directly to the ports that these devices are being plugged into. Thus when assembling these nodes, care has to be taken during assembly. The following picture shows you the correct places to plug in the USB devices.

** Note that the FONA port is only used if you are using the USB to Serial converter. **

[[images/trainDetection/pi3-usb_520.png]]

# Enabling the FONA

For more information on the FONA, visit [this](https://github.gatech.edu/llerner3/vip/wiki/3G-Integration) page.

[This](https://learn.adafruit.com/fona-tethering-to-raspberry-pi-or-beaglebone-black/overview) tutorial is good for understanding how to connect the two, but has some errors currently. The wiring is the same.

**Note that this wiring will force FONA to stay active all the time the Raspberry Pi has power.**

* FONA GND to Raspberry Pi ground.
* FONA Vio to Raspberry Pi 3.3 volt power.
* FONA GND to FONA Key.
* FONA TX to Raspberry Pi RXD.
* FONA RX to Raspberry Pi TXD.
* FONA RST to GPIO18 (Optional and not pictured. Must do this to enable hardware reset in code)


<img src="https://cdn-learn.adafruit.com/assets/assets/000/017/881/original/adafruit_products_RaspberryPi_bb.png?1404844595">

**# Please Note that if you are using the USB to serial converter, you do not have to disable the system serial!!!! #** 

The linked library on github no longer works to disable the serial connection on the PI. This can now be done using:

```bash
sudo raspi-config
```

and selecting to turn off the serial connection at boot. However, this does not appear to completely solve the issue and the solution varies by model. 

**Raspberry PI 3**

For this you need to stop the serial service to the kernel so the FONA can use the connection. Thus:

The only difference here is the commands that you will type in to stop the serial service.

```bash
sudo systemctl stop serial-getty@ttyS0     # This stops the serial service from running right now
sudo systemctl disable serial-getty@ttyS0  # Stops the serial service from coming on at boot
```

This change is because the serial is mapped to the bluetooth on the RPI3 which is a different device.

You should now be able to connect to the FONA using minicom and send it AT commands. 
```bash
minicom -D /dev/ttyS0
```
When issuing the commands 

```bash
sudo -i
cd /etc/ppp/peers/
wget https://raw.githubusercontent.com/adafruit/FONA_PPP/master/fona
nano fona
```
When editing the fona file, instead of uncommenting just the raspi line, change:

```bash
/dev/ttyAMA0     # old
``` 
To
```bash
/dev/ttyS0       # new direct connection

#or

/dev/fona        # If udev rule has been made with serial cable
``` 
You can now follow the tutorial from the Rasperry PI 2 section. 

**Raspberry PI 2**

**# Please Note that if you are using the USB to serial converter, you do not have to disable the system serial!!!! #**

For this you need to stop the serial service to the kernel so the FONA can use the connection. Thus:

```bash
sudo systemctl stop serial-getty@ttyAMA0.service     # This stops the serial service from running right now
sudo systemctl disable serial-getty@ttyAMA0.service  # Stops the serial service from coming on at boot
```

You should now be able to connect to the FONA using minicom and send it AT commands.

```bash
minicom -D /dev/ttyAMA0
```

After this is done follow the tutorial through to completion using the ppp chat script. Change the APN to "wholesale". After you run the commands

```bash
sudo pon fona      # to set up the connection
sudo ifconfig      # to check that it has been initialized properly
```
You should see a connection established like this:

![ppp connection](https://github.gatech.edu/storage/user/5026/files/9caa7152-f3aa-11e6-8998-428d436b44c6)

If you are still getting errors, check the linked tutorial for troubleshooting the chat scripts. If you get an error of (No Carrier) it is likely a billing issue. 

To check that you can get data through it use:

```bash
sudo route add default gw <ip address from ifconfig> ppp0
```

Make sure to remove it as the default connection after testing. 

To speed test the connection you can use:

```bash
wget -O /dev/null http://speedtest.wdc01.softlayer.com/downloads/test10.zip
```
This will give you a rough approximation of what kind of speeds to expect. 

Finish the tutorial to set up the ppp script to initialize on boot and you are done. 

The next step for this part of the project is to get the GPS working with the PPP connection. This involves turning the PPP on and off, while checking the GPS data in between. [This code](https://github.com/initialstate/fona-pi-zero/blob/master/fonagps.py) is a good place to start working on this issue. 

Here is the wiring connection for the FONA to the USB-Serial converter and raspberry pi. 

|  FONA  |  USB-Serial  |  RPI  |
|--------|--------------|-------|
|  GND   |     GND      |  GND  |
|  VIO   |     +5v      |  VCC  |
|  RX    |     RXD      |       |
|  TX    |     TXD      |       |
|  Key   |              |  GND  |
| Reset  |              |GPIO-23|

# Setting up the ADC

Read [this](https://github.gatech.edu/llerner3/vip/wiki/ADC-Tutorial) or [this](https://learn.sparkfun.com/tutorials/analog-to-digital-conversion) for a tutorial on the ADC.

[This](https://www.adafruit.com/product/1085) is the ADC that we are using. The ADs1115 is a 16 bit ADC that does 860 samples/sec over I2C and can run on 2v to 5v power/logic. Configuring it with the Raspberry Pi, downloading and installing the libraries, can be done by following [this tutorial](https://learn.adafruit.com/raspberry-pi-analog-to-digital-converters/ads1015-slash-ads1115).

Using the ADC in comparator mode should be investigated for future work on the node. 

Also useful for working with the ADC is i2c tools. You can install them via:

```bash
sudo apt install i2c-tools
```

To locate what i2c devices you have connected, run:

```bash
i2cdetect -y -r 1
```
You can then take the address given by the previous command and dump the contents to the terminal with:

```bash
i2cdump -y 1 <address of device (eg 0x48) b
```

Here is a wiring table for the ADC

|ADC   |  RPI  | Ultrasonic | Buck Converter|
|------|-------|------------|---------------|   
|SDA   |  SDA  |            |               |
|SCL   |  SCL  |            |               |
|GND   |  GND  |   GND      |    GND        |
|VDD   |       |   V+       |    5v Out     |
|A0    |       |   3        |               |

# Camera

The camera is a USB camera [ELP 3.6mm Omnivision](http://www.elpcctv.com/720p-usb-camera-module-usb20-omnivision-ov9712-color-sensor-support-yuy-and-mjpeg-with-36mm-lens-p-194.html). The camera is implemented onto the Beta Box through the FONA port directly on the Raspberry PI. However, it can also be connected directly through the powered USB hub. 

To access the camera from the Raspberry PI, we use OpenCV from python3. The installation guide for opencv for python3 on the raspberry pi can be found [Here](https://github.gatech.edu/llerner3/vip/wiki/Installing-OpenCV-3.2.0--OpenCV-Contrib-for-Python3-on-Raspbian-OS-for-Raspberry-PI-3). In order to connect to camera on the raspberry pi, use the following commands in python3
```python
>>> import cv2
>>> cap = cv2.VideoCapture(0) # cap gives access to the camera
```

The camera was installed on the outer edge of the box and has a plastic cover on************ top of it connected to the box via screws and water-sealed with silicon. 
<img src="https://github.gatech.edu/llerner3/vip/wiki/images/trainDetection/camera_on_box.jpeg">

#### Focusing Camera
After some movement, the camera can become out of focus on the box and it will be necessary to reconfigure box. In order to refocus the camera on the box, follow the following instructions. **Note: You will need another computer that has access to another computer with OpenCV installed**
1. Remove screws holding the plastic dome to expose the camera
2. Disconnect the camera from the RPI and connect to your computer
3. Run the following script [refocus_camera.py](https://github.gatech.edu/llerner3/vip/blob/VIP_Fall2017/TrainDetecton/refocus_camera.py) on your computer
4. Adjust camera until appears in focus on computer monitor
5. Connect camera back to RPI and place plastic dome on top of camera

#### Running Scripts
The code is currently run on the **RerunCamera.py** and **camera.py**. The sentinel script **RerunCamera.py** currently supervises the **camera.py** because of [issue 299](https://github.gatech.edu/llerner3/vip/issues/299). The script needs to be improved such that the error does not occur. Additionally, the sentinel script can be moved into **TrainSensors.py**. Current attempted solutions and arising problems located on issue page. In order to run the script, either run 
```bash
$ python3 camera.py
# OR
$ python3 RerunCamera.py
```
For more info on the specifics of how to run the sentinel script along with the camera script, look at the specific files for documentation on how to run.
# Temperature and Humidity

The internal box temperature/humidity in the train box is monitored by an [Am2315](https://www.adafruit.com/product/1293). This sensor has a few problems with it that you need to be aware of. The datasheet has the incorrect i2c device id listed. The correct one is 0x5c. This can be found by quickly calling the following command twice:

[[images/trainDetection/finding_aosong_id.PNG]]

```bash
sudo i2cdetect -y 1
```
You must call it 2 times in at least 2 seconds to wake the device up. It spends most of its time in sleep mode and only wakes up upon request. This is to keep the circuitry from interfering with the humidity detection. 

Also, the i2c communication is non-standard and it does not store the information in user-accessible registers. More information can be found [here](http://sopwith.ismellsmoke.net/wp-content/uploads/2014/03/PI-How-To-AM2315.pdf).

Wiring the sensor is fairly straightforward. **Note that SDA and SCL requires 10k ohm pull-up resistor connected to +5v**

|  Aosong |   RPI  |
|---------|--------|   
|  yellow |   SDA  |
|  white  |   SCL  |
|  Black  |   GND  |
|  Red    |   +5v  |

After that you need to install [this](https://github.com/roder/aosong) library. 

This should now allow you to query the sensor in the control script. There is currently an issue with the way that we are polling this sensor that means it is not always returning a value (7/19/2017). 

# Accelerometer

The [accelerometer](https://www.adafruit.com/product/2019) we are using is the MMA8451. It is a Triple-Axis Accelerometer with a 14-bit ADC. It is currently wired to and used by the Nano. Here is the wiring diagram:

**Note GND and VIN are on the Nano not the buck converter**

|MMA8451  |  Nano |
|---------|-------|   
|SDA      |   SDA |
|SCL      |   SCL |
|GND      |   GND |
|VIN      |   +5v |

It currently is set up to operate via the [Lidar and Accelerometer code](https://github.gatech.edu/llerner3/vip/blob/VIP_Spring2017/TrainDetecton/lidarAndAccel.ino). It currently only calculates and transmits acceleration data that has been normalized. We should expand this to velocity, displacement and then vibration later if necessary. It is possible to actually enable this in the hardware of the chip (ref: [here](http://cache.freescale.com/files/sensors/doc/app_note/AN4070.pdf))

Some excellent resources for information on detecting vibration with accelerometers can be found [here](https://physics.stackexchange.com/questions/153159/calculate-speed-from-accelerometer) and [here](https://www.bksv.com/media/doc/br0094.pdf)

After we have recorded what effect a train has on this sensor we will have a better idea of what we need to calculate to detect a train event. This mostly depends on how much displacement the train passage has on the sensor. 

# Vibration Sensors

[Here](https://www.adafruit.com/product/1766), [here](https://www.adafruit.com/product/2384) and [here](https://www.adafruit.com/product/1767) are the vibration sensors that we are using. The idea is that the train's vibration will displace the spring inside the sensors, thus giving us another indication of when the train passes by the node. These sensors act as a normally open switch, causing a connection when vibration has connected the spring with the post. By using the RPI's interrupt system, we can capture when the springs make a connection. [Here](http://raspi.tv/2013/how-to-use-interrupts-with-python-on-the-raspberry-pi-and-rpi-gpio-part-3) is a tutorial for working with interrupts on the RPI. 

These sensors are inside the NEMA box, and thus may not be impacted by the passage of the train. We decided to put all three inside to test and see which level of spring stiffness is correct. When putting the springs in your design, it is ideal to solder wires to the end of them and then use heat shrink tubing to support the sensor + wire as shown in this [tutorial](https://learn.adafruit.com/gemma-led-sneakers/solder-gemma-and-sensor). Unfortunately, these sensors are extremely delicate, so take your time and be careful. They also look the same, so it is necessary to pay careful attention to the color of tubing you give them. In the beta box design, its:

* Fast - 18010P - Green 
* Medium - 18020P - Blue
* Slow - 18030P - Red

The sensors are not polarized, so it does not matter which way you connect them to the RPI. Simply connect one side to GND and the other to the GPIO on the RPI. Here is the wiring table:

| Fast | Medium | Slow | RPI  |
|------|--------|------|------|
| Red  |        |      |GPIO13|
|      |  Red   |      |GPIO19|
|      |        | Red  |GPIO26|
| BLK  |  BLK   | BLK  | GND  |

In the control script, we set these sensors as interrupts on their respective GPIO's. We set the internal resistors to be pull up's, so that when a connection is made on the inside of the spring, it will pull the GPIO's reading down to 0. We set the trigger of these sensors on the falling edge, assign them to their interrupt handlers, and add a debounce time. 

```python
#Setup for the gpio interrupts
GPIO.setmode(GPIO.BCM)

GPIO.setup(13, GPIO.IN, pull_up_down=GPIO.PUD_UP)   #fast
GPIO.setup(19, GPIO.IN, pull_up_down=GPIO.PUD_UP)   #medium
GPIO.setup(26, GPIO.IN, pull_up_down=GPIO.PUD_UP)   #slow
    
GPIO.add_event_detect(13, GPIO.FALLING, callback=fastVibration, bouncetime=3000)
GPIO.add_event_detect(19, GPIO.FALLING, callback=mediumVibration, bouncetime=3000)
GPIO.add_event_detect(26, GPIO.FALLING, callback=slowVibration, bouncetime=3000)
```
When they trigger, a thread will spawn and go to the interrupt handler that has been specified. Note that the channel argument is required. 

```python
def fastVibration(channel):
    logging.info('Fast Triggered')
    global fast_vibration_flag
    fast_vibration_flag=True
        
def mediumVibration(channel):
    logging.info('Medium Triggered')
    global medium_vibration_flag
    medium_vibration_flag=True
                
def slowVibration(channel):
    logging.info('Slow Triggered')
    global slow_vibration_flag
    slow_vibration_flag=True
```
We only change the status of the global flag associated with each sensor in their interrupt handlers. We do this, because we want to tell the main loop that they have been triggered. If we tried to change the global data dictionary and then reset the flag to false in the interrupt handlers, it would lead to issues with transmitting that these sensors had been triggered. Thus, in the main loop we check the flags to see if they have been triggered since the last transmission, if so we update the dictionary, and then after we attempt a transmission we set the flags back to false. Here is the code:

```python
#Check if vibration sensors have been triggered
mutex.acquire()
try:
if fast_vibration_flag is True:
    data['Fast Vibration Flag'] = True
    fast_vibration_flag = False
if medium_vibration_flag is True:
    data['Medium Vibration Flag'] = True
    medium_vibration_flag = False
if slow_vibration_flag is True:
    data['Slow Vibration Flag'] = True
    slow_vibration_flag = False
finally:
    mutex.release()

# Here we would attempt to transmit the information to the server

#Set vibration sensor flags back
mutex.acquire()
try:
    data['Fast Vibration Flag'] = False
    data['Medium Vibration Flag'] = False
    data['Slow Vibration Flag'] = False
finally:
    mutex.release()
```


# Microphone

Here is a page outlining the basics of [audio event detection](https://github.gatech.edu/llerner3/vip/wiki/Audio-Event-Detection). The train detection event has not been completely determined yet, but the latest code can be found [here](https://github.gatech.edu/llerner3/vip/tree/VIP_Spring2017/TrainDetecton).

[Here](https://github.gatech.edu/llerner3/vip/wiki/%5Bv1.0%5D-Microphone) and [Here](https://github.gatech.edu/llerner3/vip/wiki/Audio-sensor) are the links to the previous work on the microphone for this class. 

To find what device you are using you can type

```bash
lsusb

# or

cat /proc/asound/cards
```
This will give you a list of the audio devices that you have plugged in. The device id number is located by the entry in cards. Most tutorials have you changing your /usr/share/alsa/alsa.conf to match the number, but a far easier method is to get the PI to assign a device id of 0 to the USB mic. This is usually done automatically, but can be manually done by following [this guide](http://raspberrypi.stackexchange.com/questions/40831/how-do-i-configure-my-sound-for-jasper-on-raspbian-jessie).

When you first use PyAudio there will be a bunch of warning messages and errors about the audio connection. These can be removed by placing "defaults." in front of every line that is generating an error. For example change:

```bash
pcm.device 0

# to

defaults.pcm.device 0
```
the file to change is located here:
```bash
/usr/share/alsa/alsa.conf
```
This should get rid of the Alsa error messages when you attempt to open the audio connection. 

Wiring the MIC is as follows:


|MIC      |  Microphone Jack Converter |    PSU  |
|---------|----------------------------|---------|   
|Red      |                            |  +12v   |
|Black    |   GND Wire                 |   GND   |
|Yellow   |   Red and Black            |         |

The microphone jack converter is then plugged into the purple port on the USB adapter, which is in turn plugged into a USB port on the RPI. It is then plugged into the USB port extender that sits inside the node.

## Audio Privacy

Even though we do not store audio files, it is a concern for most people when they hear that we do audio measurements. Therefore, some preliminary research has been done to identify ways that we can remove voices from any audio data even if we are just streaming and discarding it. The most interesting approach, that has been discovered thus far, is presented in [this paper](https://www.fxpal.com/publications/audio-privacy-reducing-speech-intelligibility-while-preserving-environmental-sounds.pdf). In future semesters, we may choose to implement this or some other protective measure. The author of the paper responded to an email we sent her about the project and provided us with [some implementation examples](https://github.gatech.edu/llerner3/vip/files/190/audio.samples.zip)

# Distance Sensors

For more information on the Distance Sensors, please read [this](https://github.gatech.edu/llerner3/vip/wiki/Distance-Sensors).

Wiring Table for Lidar and Ultrasonic:

|ADC        |   Nano | Ultrasonic |   Lidar    |
|-----------|--------|------------|------------|   
|A0         |        |     3      |            |
|           |   GND  |   GND      |    Black   |
|           |   +5v  |            |    Red     | 
|           |    A4  |            |    Blue    |
|           |    A5  |            |    Green   |
|           |        |  V+ -> +5v |            |

# RGB Led

We wanted to implement an RGB Led in the train node, as we desired to transmit more information than the fact the box was receiving power. This should help with diagnosing issues during deployments. 

The only [RGB LED](https://www.adafruit.com/product/1260) that we have is one that does not work with the raspberry pi due to timing requirements, but will work with the Nano. Therefore, we have implemented it in a rather naive fashion. Three of the Raspberry Pi's GPIO's are connected to three of the digital in pins on the arduino nano. Depending on the binary combinations of the pins being high and low the color of the LED changes to reflect the current state of the control script.

Here is the wiring table for the LED. **Note the upward arrow points to the LED**:

| RPI  | RGB LED | NANO |
|------|---------|------|
|  GND |    -    | GND  |
|      |    +    | +5v  |
|      |    ↑    |  D2  |
|GPIO16|         |  D3  |
|GPIO20|         |  D4  |
|GPIO21|         |  D5  |

Here is the state table representing what the lights mean:

| 16 |  20  | 21  | Output |
|----|------|-----|--------|
|  0 |  0   |  0  |  OFF   |
|  0 |  0   |  1  |  RED (Script Started)|
|  0 |  1   |  0  |  GREEN (Data Send Success)|
|  0 |  1   |  1  |  BLUE (All Fields in Dictionary)|
|  1 |  0   |  0  |  YELLOW (Not Implemented)|
|  1 |  0   |  1  |  Orange (Not Implemented)|
|  1 |  1   |  0  |  PURPLE (Data Send Fail)|
|  1 |  1   |  1  |  CYAN (Fields Missing in Dictionary)|

The yellow and orange states are not implemented, because in the case of yellow it did not work well and in the case of orange did not illuminate at all. However, until we determine more states that we want to express, this should be sufficient for our purposes. 

# Connection to AQ Node

We have two methods of connection an air quality node to a train node. The first is through a direct USB connection. This requires setting up the proper [alias](#device-assignment). The second is through a NRF24L01+ radio link. The N02 and 03 data is continually transmitted to the train node and updated in the data dictionary. 

For more information regarding this link please refer to [Wireless Communication](https://github.gatech.edu/llerner3/vip/wiki/Wireless-Communication). Here is the wiring table from the RPI to the NRF device:

|    RPI     |     NRF24L01     | 
|------------|------------------|
|    3.3v    |      VCC         | 
|    GND     |      GND         |
|   GPIO8    |      CSN         |
|   GPIO17   |      CE          |
|   GPIO10   |      MOSI        | 
|   GPIO11   |      SCK         | 
|   GPIO9    |      MISO        | 
|            |      IRQ         |

# Real Time Clock

The RPI normally pulls the date and time from an NTP server automatically with it's internet connection. However, for the times that the node does not have an active internet connection, we have included an RTC. This is [the RTC](https://www.adafruit.com/product/3013) that we are using, with the [breakout board](https://www.adafruit.com/product/1870) for the coin cell, because we do not have the right size for the onboard battery holder that comes with the RTC. Follow [this tutorial](https://learn.adafruit.com/adding-a-real-time-clock-to-raspberry-pi?view=all) to enable the RTC with the RPI. Here is the wiring table.

| DS3231 RTC | Coin Cell Holder | RPI |
|------------|------------------|-----|
|   GND      |        GND       | GND |
|   Vin      |                  | +3.3|
|   Bat      |        3V        |     |
|   SDA      |                  | SDA |
|   SCL      |                  | SCL |

# Communication With the Server

For some background on the server read [Accessing Server Data](https://github.gatech.edu/llerner3/vip/wiki/%5Bv1.0%5D-Accessing-Server-Data) and [Node to Server Communication](https://github.gatech.edu/llerner3/vip/wiki/%5Bv1.0%5D-Node-to-Server-Communication). Note that some of this data is out of date. The script used in the node to server communication is an updated version of the old script and can be found in the code repo under the train detection folder. 

The mongoDb server is located at techcities.vip.gatech.edu. To get the node to communicate with the server you need the required security certificates. Information on how to generate new ones can be found [here](https://github.gatech.edu/llerner3/vip/wiki/Creating-SSL-TLS-Certificates-for-New-Hosts), but note that all nodes are currently using the same certificates to enable remote software updates.

The security certificates that allow us to communicate with the server are located in /usr/security/ for the train node. For a fresh build you need to ask Jude or Jay for a copy of these. You can then use winSCP to transfer the files to the PI and extract the tar file. They should be located one directory above SSLClient.py. Please note that in order to get the cronjob to execute correctly, you can NOT use relative directory references in SSLClient.py. For example:

```python
ca_certs="../security/cacert.crt",   #This will break things

# instead use...

ca_certs="/usr/security/cacert.crt",
```
Repeat this for any file locations in your script. In the future we could rewrite the script to use os.path.join().

To access the MongoDB server you have to be on the school network or use the anyconnect VPN to connect to:

```
anyc.vpn.gatech.edu
```

after that use putty and connect via 

```
<username>@techcities.vip.gatech.edu.
```
Note that to access the data, you have to have sudo privileges. After login type:

```bash
su <username>

# after successful login...

cd /home/mongodb/
./start_mongo_logged_in_as_python_ssl_server.sh
```
This will log you into the mongoDB server that has the data. To search for the most recent entries type:

```
db.incoming_sensor_data.find().sort({ "_id" : -1}).limit(5).pretty()
```
To find a node based on id use:
```
db.incoming_sensor_data.find({ "Identity" : "Train Node!").sort({ "_id" : -1}).limit(5).pretty()
```
If the server has crashed (right now happens very frequently), you can tell if there are no updates, exit mongoDB and refresh the server.

```bash
exit

cd cronnScripts/
sudo ./refreshServer.sh
```
This should restart the server and allow new data to be entered in. 

If you would like to watch the server fail in real time, a script has been added for your convenience! Simply run:

```bash
sudo ./start_mongostat.sh
``` 
When the insert numbers all start becoming *0, then your server has froze and needs to be restarted per above instructions.

# Relevant Issues
***
## [Issue 226: Train Detection](https://github.gatech.edu/llerner3/vip/issues/226)

## [Issue 262: PyAudio Issues](https://github.gatech.edu/llerner3/vip/issues/262)

## [Issue 171: New Sensor Integration](https://github.gatech.edu/llerner3/vip/issues/171)

## [Issue 239: Chlorine Gas Sensor](https://github.gatech.edu/llerner3/vip/issues/239)