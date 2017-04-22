# Table of Contents

1. [Overview](#overview)
    1.  [Prototype](#prototype)

2. [Setting up PI](#setting-up-pi)

3. [Enabling the FONA](#enabling-the-fona)

4. [Setting up the ADC](#setting-up-the-adc)

5. [Microphone](#microphone)
    1.  [Audio Privacy](#audio-privacy)
    2.  [Detecting an Audio Event](#detecting-an-audio-event)
    3.  [Papers on Audio Events](#papers-on-audio-events)

6. [Distance Sensors](#distance-sensors)

7. [Relevant Issues](#relevant-issues)

# Overview

<img src = "https://github.gatech.edu/storage/user/5026/files/d8065582-2563-11e7-8ce4-31be249fb592">

The city of Decatur has requested that we build nodes capable of detecting when trains pass through the city as well as the detection of atmospheric chlorine. This page aims to detail the processes the team took on thisissue. We are currently using raspberry pi's to develop the basis for the project. For some references to older work using pi's refer to [this page](https://github.gatech.edu/llerner3/vip/wiki/getting_started_testing_sensors). 

The train track in Decatur is a CSX line that runs at a variable time. The goal is to produce a detection node that can sense the trains before they come into the city and relay this information in a useful manner. The most widely used methods to detect if a train is on a given track involve physical interaction with the rails, however this is not available to us. With this in mind, the team considered many sensors and decided that the following are the most useful for this application:

* Sonar
* Lidar
* Microphone
* Vibration 
* Camera
* Laser

For the final Spring 2017 design, only Lidar, Sonar and a Microphone are used for the actual detection of a train passage. To speed up prototyping Raspberry PI 3's were used, but this will change in future iterations of the design.

At the Decatur sites we are planning to place the nodes, there will not be an internet connection provided. This required us to enable a mobile data connection from a [FONA](3G-Integration). 

To work remotely with a raspberry pi in the lab, you need to have the pi connected to the Ethernet switch on the wall. This will enable you to ssh into the configlab machine and from there ssh into the raspberry pi. The commands to do so are:

```
ssh <username>@configlab2.vip.gatech.edu
ssh pi@raspberrypi.local
```
The password should either be raspberry or general design. 

The latest code for this project is located [here](https://github.gatech.edu/llerner3/vip/tree/VIP_Spring2017/TrainDetecton).

## Prototype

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

```
0 * * * * ~/record_audio.sh 3559
```

Save this in a location as crontab.txt. To schedule the job use:

```
crontab crontab.txt
```
This command should give you no feedback if successful. To check the schedule run:
```
crontab -l

#pi@raspberrypi:~/record $ crontab -l
#0 * * * * ~/record_audio.sh 3559
```
To remove a job:
```
crontab -r
```
Each file is around 650,000 KB or .675 GB. With the SD card having 19.4 GB free, this should give us approximately 29-30 hours of recording.  

# Setting up PI

The RPI is running off of a raspbian image that can be found [here](https://www.raspberrypi.org/downloads/raspbian/). The official raspberry pi page has instructions on how to set-up the SD card as well. 

When getting a new RPI to work with it is important that you do not forget to enable i2c, serial, ssh, etc. Also it is important to put the pi operating in headless mode. All of this can be done under:

```
sudo raspi-config
``` 

# Enabling the FONA

For more information on the FONA, visit [this](https://github.gatech.edu/llerner3/vip/wiki/3G-Integration) page.

[This](https://learn.adafruit.com/fona-tethering-to-raspberry-pi-or-beaglebone-black/overview) tutorial is good for understanding how to connect the two, but has some errors currently. The wiring is the same.

**Note that this wiring will force FONA to stay active all the time the Raspberry Pi has power.**

* FONA GND to Raspberry Pi ground.
* FONA Vio to Raspberry Pi 3.3 volt power.
* FONA GND to FONA Key.
* FONA TX to Raspberry Pi RXD.
* FONA RX to Raspberry Pi TXD.

<img src="https://cdn-learn.adafruit.com/assets/assets/000/017/881/original/adafruit_products_RaspberryPi_bb.png?1404844595">

The linked library on github no longer works to disable the serial connection on the PI. This can now be done using:

```
sudo raspi-config
```

and selecting to turn off the serial connection at boot. However, this does not appear to completely solve the issue and the solution varies by model. 

**Raspberry PI 3**

For this you need to stop the serial service to the kernel so the FONA can use the connection. Thus:

The only difference here is the commands that you will type in to stop the serial service.

```
sudo systemctl stop serial-getty@ttyS0     //This stops the serial service from running right now
sudo systemctl disable serial-getty@ttyS0  //Stops the serial service from coming on at boot
```

This change is because the serial is mapped to the bluetooth on the RPI3 which is a different device.

You should now be able to connect to the FONA using minicom and send it AT commands. 
```
minicom -D /dev/ttyS0
```
When issuing the commands 

```
sudo -i
cd /etc/ppp/peers/
wget https://raw.githubusercontent.com/adafruit/FONA_PPP/master/fona
nano fona
```
When editing the fona file, instead of uncommenting just the raspi line, change:

```
/dev/ttyAMA0     //old
``` 
To
```
/dev/ttyS0       //new
``` 
You can now follow the tutorial from the Rasperry PI 2 section. 

**Raspberry PI 2**

For this you need to stop the serial service to the kernel so the FONA can use the connection. Thus:

```
sudo systemctl stop serial-getty@ttyAMA0.service     //This stops the serial service from running right now
sudo systemctl disable serial-getty@ttyAMA0.service  //Stops the serial service from coming on at boot
```

You should now be able to connect to the FONA using minicom and send it AT commands.

```
minicom -D /dev/ttyAMA0
```

After this is done follow the tutorial through to completion using the ppp chat script. Change the APN to "wholesale". After you run the commands

```
sudo pon fona      //to set up the connection
sudo ifconfig      //to check that it has been initialized properly
```
You should see a connection established like this:

![ppp connection](https://github.gatech.edu/storage/user/5026/files/9caa7152-f3aa-11e6-8998-428d436b44c6)

If you are still getting errors, check the linked tutorial for troubleshooting the chat scripts. If you get an error of (No Carrier) it is likely a billing issue. 

To check that you can get data through it use:

```
sudo route add default gw <ip address from ifconfig> ppp0
```

Make sure to remove it as the default connection after testing. 

To speed test the connection you can use:

```
wget -O /dev/null http://speedtest.wdc01.softlayer.com/downloads/test10.zip
```
This will give you a rough approximation of what kind of speeds to expect. 

Finish the tutorial to set up the ppp script to initialize on boot and you are done. 

The next step for this part of the project is to get the GPS working with the PPP connection. This involves turning the PPP on and off, while checking the GPS data in between. [This code](https://github.com/initialstate/fona-pi-zero/blob/master/fonagps.py) is a good place to start working on this issue. 

# Setting up the ADC

[This](https://www.adafruit.com/product/1085) is the ADC that we are using. The ADs1115 is a 16 bit ADC that does 860 samples/sec over I2C and can run on 2v to 5v power/logic. Configuring it with the Raspberry Pi, downloading and installing the libraries, can be done by following [this tutorial](https://learn.adafruit.com/raspberry-pi-analog-to-digital-converters/ads1015-slash-ads1115).

Using the ADC in comparator mode should be investigated for future work on the node. 

Also useful for working with the ADC is i2c tools. You can install them via:

```
sudo apt install i2c-tools
```

To locate what i2c devices you have connected, run:

```
i2cdetect -y -r 1
```
You can then take the address given by the previous command and dump the contents to the terminal with:

```
i2cdump -y 1 <address of device (eg 0x48) b
```

# Microphone

[Here](https://github.gatech.edu/llerner3/vip/wiki/%5Bv1.0%5D-Microphone) and [Here](https://github.gatech.edu/llerner3/vip/wiki/Audio-sensor) are the links to the previous work on the microphone for this class. Please note that the connection in the first link diagram is incorrect. 

To find what device you are using you can type

```
lsusb

or

cat /proc/asound/cards
```
This will give you a list of the audio devices that you have plugged in. The device id number is located by the entry in cards. Most tutorials have you changing your /usr/share/alsa/alsa.conf to match the number, but a far easier method is to get the PI to assign a device id of 0 to the USB mic. This is usually done automatically, but can be manually done by following [this guide](http://raspberrypi.stackexchange.com/questions/40831/how-do-i-configure-my-sound-for-jasper-on-raspbian-jessie).

When you first use PyAudio there will be a bunch of warning messages and errors about the audio connection. These can be removed by placing "defaults." in front of every line that is generating an error. For example change:

```
pcm.device 0

to

defaults.pcm.device 0
```
the file to change is located here:
```
/usr/share/alsa/alsa.conf
```
This should get rid of the Alsa error messages when you attempt to open the audio connection. 

## Audio Privacy

Even though we do not store audio files, it is a concern for most people when they hear that we do audio measurements. Therefore, some preliminary research has been done to identify ways that we can remove voices from any audio data even if we are just streaming and discarding it. The most interesting approach, that has been discovered thus far, is presented in [this paper](https://www.fxpal.com/publications/audio-privacy-reducing-speech-intelligibility-while-preserving-environmental-sounds.pdf). In future semesters, we may choose to implement this or some other protective measure. The author of the paper responded to an email we sent her about the project and provided us with [some implementation examples](https://github.gatech.edu/llerner3/vip/files/190/audio.samples.zip)

## Detecting an Audio Event

After successfully connecting the mic, the audio processing was done using sci-py and numpy libraries. The audio train detection event has not been completely determined due to a lack of data from the site, but the latest code can be found [here](https://github.gatech.edu/llerner3/vip/tree/VIP_Spring2017/TrainDetecton). 

Depending on the location of the node and the behaviour of the train as it passes, we should be able to identify the place in the audio data where the train is present. There are a variety of methods for determining this, but some of the most probable are: The identification of a specific frequency or frequency band, via an fft, that is unique to the train, calculating the root mean square of the audio sample and comparing it to previous samples to see if an increase indicates a train detection event, or determining an increase in the amplitude that indicates train presence.

The current code takes in a sample of audio data, performs a fft of the data, returns the frequency components of the audio, and identifies frequencies of interest. As a testing measure, it also plots the signal and fft of the audio data. 

Future work on the code should include the storage of previous values of relevant analysis (RMS, Frequency, etc.) to determine changes over time. 

## Papers on Audio Events

* [Listening to Caltrain: Analyzing Train Whistles with Data Science](https://svds.com/listening-caltrain/)
* [Towards Event Detection in an Audio-Based Sensor
Network](https://pdfs.semanticscholar.org/cd34/eaa0029ba9f6cfc4a1ed64722e05a476079f.pdf)
* [Acoustic Event Detection Using Machine Learning: 
Identifying Train Events](http://cs229.stanford.edu/proj2012/McKennaMcLaren-AcousticEventDetectionUsingMachineLearningIdentifyingTrainEvents.pdf)
* [PREDICTION OF GROUND VIBRATION FROM
RAILWAYS](http://doutoramento.schiu.com/referencias/outras/Suhairy,%20Sinan%20al.pdf)

# Distance sensors
*insert block diagram*
*insert image*
## Basic Setup

The experimental setup is shown in the block diagram above.  Each  block  in  the  setup (including the Arduino and the Pi)  is  powered from 5V that is stepped down from a 12V power supply (except the ADS1115, which is powered from the 3.3V pin from the Pi). The    ultrasonic    sensor    outputs    an    analog    voltage corresponding  to  the  distance  it  reads,  which  goes  into the  ADS1115  analog  to  digital  converter,  which  is  then connected to the Raspberry Pi through I2C protocol. The LIDAR  sensor  is  connected  first  to  an  Arduino  Nano through  I2C,  then  the  Nano   is   connected  to  the   Pi through  USB  cable  and  transmits  data  to  it  through serial.

## Ultrasonic sensor
At the basic level, the ultrasonic sensor detects objects by sending a sound wave out and waiting for it to be reflected back to the unit. The ultrasonic sensor used in this study is the MaxBotix MB7363 HRXL-MaxSonar-WRLS Outdoor sensor found [here](http://www.maxbotix.com/Ultrasonic_Sensors/MB7363.htm). It can detect objects up to a maximum range of 10m (10,000mm), and has an analog output on pin 3 which outputs a voltage from 0 to Vdd, which in our case is 5V. 

So to use it, simply connect pin 6 to the Vdd (5V) rail and pin 7 to the GND rail. Then connect pin 3 to your analog to digital converter module. You need to do this because Raspberry Pis don't have an analog input (ADC) built in. In this implementation, an [Adafruit ADS1115](https://www.adafruit.com/product/1085) 16-bit ADC is used. Before being able to interpret the ADCs readings, you need to know how an ADC works.

### ADC Usage
If you don't know how to set up the ADC with the Pi (ADS1115) scroll up to that section. 

Basically, an ADC will convert an analog voltage that goes into it to a digital number of counts that it will spit out on its I2C bus. Based on what voltage input you tell the ADC, it will output a count corresponding to it. The max count that the ADC will send out is just 2^(number of bits) or 2^(number of bits-1) if it's going to be used in signed mode. The ADS1115 will be used in signed mode, so its max count is 2^15 = 32768.

These counts are directly proportional to the max input voltage that the ADS is expecting. For example, if the max input voltage is 4.096V, then a reading of 32768 on the I2C bus means 4.096V is being read on the ADC, and 32768/4.096 = 8 counts will be outputted for each 1mV, or 1 count per 0.125mV. 

You can set the max voltage to expect by changing the gain value in the Raspberry Pi python code that imports the ADS1115 library. A basic example can be seen [here](https://github.com/adafruit/Adafruit_Python_ADS1x15/blob/master/examples/simpletest.py) and full use is also seen in the [control script](https://github.gatech.edu/llerner3/vip/blob/VIP_Spring2017/TrainDetecton/TrainSensors.py) for the Train Detection under the ultrasonic thread. 

In our case, we will use a gain parameter of 2/3, which corresponds to a max input voltage of 6.144V. A gain parameter of 1 will not be enough, since the max voltage for that is 4.096, and the max output voltage of the ultrasonic sensor is going to be very close to its supply voltage (5V) to correspond to a distance of 10,000mm.

Now, the math is simple. Since we are ever only going to get 5V instead of 6.144V from the ultrasonic, the max count we can expect from the ADS1115 is (5/6.144)*32768 = 26667 counts. And since 5V = 26667 counts = 10,000mm =>
the conversion factor from counts to mm is 26667/10000 = 2.6667. So now all we have  to do is divide the counts we read on the Pi and divide by 2.6667, and we will get the millimeter reading of the ultrasonic sensor!

The MB7363 sensor datasheet used this same logic for a 10-bit unsigned ADC, so their conversion factor is (2^10)/10000 = divide by 0.1024, or multiply by about 10, which is what they write.  The code to implement all this is linked in the repo and the above paragraphs.

The ultrasonic sensor also outputs its reading through serial protocol on a different pin, but this pin is not used because the RX/TX pins are used to gain access into the Raspberry Pi with a computer when no network is available. More information on how to do this is below. 

## LIDAR Sensor

The LIDAR (Light Imaging, Detecting, And Ranging) works in a similar manner to the ultrasonic sensor, except instead of emitting a sound wave, it emits a concentrated beam of light. It finds the distance by measuring how long it takes for the light to be reflected, using the known speed of light.

The LIDAR module used in this study is the [Garmin LIDAR-Lite v3](https://www.google.com/webhp?sourceid=chrome-instant&ion=1&espv=2&ie=UTF-8#q=garmin+lidar+lite+v3). It can detect objects up to a maximum range of 40m (4,000cm) and simply outputs its reading in centimeters through the I2C protocol. As mentioned before, the Raspberry Pi did not have an open source library to interface with the LIDAR but the Arduino did. Therefore, the Arduino Nano handles the LIDAR readings, calculates the exponential moving average (see section 3A), and sends it to the Raspberry Pi using serial protocol over a mini-USB to USB Type A cable. The default data transfer rate of the LIDAR is 100kbits/sec, and the baud rate of the serial USB connection is 115200 bits/sec, which assures that data will be transferred on time to the Raspberry Pi. 

The way to use the LIDAR is to connect its red wire to 5V, the black wire to GND, the green wire to A5 on the Arduino Nano (SCL) and the blue wire to A4 on the Arduino (SDA). Then simply download [this](https://github.com/garmin/LIDARLite_v3_Arduino_Library) library and follow [this](https://github.com/garmin/LIDARLite_v3_Arduino_Library/bob/master/examples/GetDistanceI2c/GetDistanceI2c.ino) example to get readings from the LIDAR. 

## Exponential Moving Average (EMA)
The exponential moving average is a of moving average, very similar to a simple moving average, which is usually the first moving average that most think to implement. The difference is that each value is weighted equally in a  simple moving average, whereas in an EMA more recent values are given a higher weight in the exponential moving average.  

The way to implement a simple moving average of length N is to collect N samples, find the mean of the samples (sum the samples and divide by N), and when a new sample is collected, replace the oldest sample with the new one. The mean is then calculated again, and this cycle continues, with each value having a constant weight of 1/N when it is in the window, and 0 when it is not. In C, which is what the Arduino Nano is programmed in, requires a buffer to remember past values and drop the oldest one as newer ones come in. This is memory intensive and time consuming. Furthermore, an equal weighting of 1/N is not ideal because when looking for a train, more recent values should be emphasized to trigger a faster detection.  On the other hand,  Figure 4 shows the weighting scheme of an  exponential moving average. Notice how the weighting of older samples decays exponentially. 

The exponential moving average can be easily calculated with only the current moving average and the most recent input with 

EMA = α * input + (1-α) * EMA                                  

Where 

α = 2/(N+1) (2) 

and where N is the desired window length. Note that no buffer is needed, which makes programming the solution extremely simple. In this experiment, N(ultrasonic) is set to 4, and  N(LIDAR)  is  set  to  100.  This  is  because  the  ultrasonic sensor samples at a much slower rate than the LIDAR.

# Relevant Issues
***
## [Issue 226: Train Detection](https://github.gatech.edu/llerner3/vip/issues/226)

## [Issue 262: PyAudio Issues](https://github.gatech.edu/llerner3/vip/issues/262)

## [Issue 171: New Sensor Integration](https://github.gatech.edu/llerner3/vip/issues/171)

## [Issue 239: Chlorine Gas Sensor](https://github.gatech.edu/llerner3/vip/issues/239)