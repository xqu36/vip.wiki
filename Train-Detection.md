# Table of Contents

1. [Overview](#overview)

2. [Setting up SD card](getting_started_raspberry_pi_3#setting-up-sd-card)
3. [Enabling the FONA](getting_started_raspberry_pi_3#enabling-the-fona)
4. [Microphone](getting_started_raspberry_pi_3#microphone)

# Overview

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
 
# Setting up SD card

The RPI is running off of a raspbian image that can be found [here](https://www.raspberrypi.org/downloads/raspbian/). The official raspberry pi page has instructions on how to set-up the SD card as well. 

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

# Microphone

[Here](https://github.gatech.edu/llerner3/vip/wiki/%5Bv1.0%5D-Microphone) is the link to the previous work on the microphone for this class. Please note that the connection in the diagram is incorrect. 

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