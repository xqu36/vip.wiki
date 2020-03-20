# Table of Contents

1. [Overview](#overview)

2. [Adafruit Fona](3G-Integration#adafruit-fona)
    1. [Important Notes](3G-Integration#important-notes)
    2. [Pinout Explanations](3G-Integration#pinout-explanations)
    3. [FONA Basics](3G-Integration#fona-basics)
    4. [SSL on FONA](3G-Integration#ssl-on-fona)
    5. [GPS and Geo Fencing](3G-Integration#gps-and-geo-fencing)
    6. [Working with the Zedboard](3G-Integration#working-with-the-zedboard)
    7. [FONA and Raspberry PI](3G-Integration#fona-and-raspberry-pi)

3. [ATT IOT](3G-Integration#att-iot)
    1. [Kit Contents](3G-Integration#kit-contents)
    2. [Working with the Kit](3G-Integration#working-with-the-kit)
    3. [The Basics](3G-Integration#the-basics)
    4. [Sending Data to the Server](3G-Integration#sending-data-to-the-server)

5. [ARTY Baseline](3G-Integration#arty-baseline)

6. [SSL and HTTP](3G-Integration#ssl-and-http)

7. [References and Downloads](3G-Integration#references)
    1. [FONA](3G-Integration#references-and-downloads-fona)
    2. [ATT IOT & Arty](3G-Integration#references-and-downloads-att-iot)
    3. [SSL](3G-Integration#references-and-downloads-ssl)
    4. [HTTP](3G-Integration#references-and-downloads-http)

# Overview

We are motivated to have 3G in the sensor nodes as a backup for situations where we do not have access to a wired internet connection or a wireless network. Adding a 3G module will also allow us to send and receive SMS messages as well as make phone calls. Both of which are avenues to make the boxes interactive with the public, for the team or researchers to get status updates on the box, etc. If we chose to go with the FONA and decide to add a speaker, it would enable us to communicate with the installer via cellphone. 

Both the FONA and the ATT IOT system use a [modem](http://www.explainthatstuff.com/modems.html) for connecting to the internet that is based off the original [Haynes AT command set](https://en.wikipedia.org/wiki/Hayes_command_set). These devices operate in either command mode, where data sent to the modem is interpreted as commands to be executed, or data mode, where the information sent to the local modem is passed on to the remote modem. The set of commands that a modem will accept is usually the original core AT set that can be found [online](http://michaelgellis.tripod.com/modem.html) and the functions enabled by the chip set vendor. 

**Definitions and Background Reading**

[GPRS](https://en.wikipedia.org/wiki/General_Packet_Radio_Service) - General packet radio service is the standard for sending data over GSM networks. Supports IP (internet protocol) and PPP (Point to Point Protocol). 

[GSM](https://en.wikipedia.org/wiki/GSM) - Global System for Mobile Communications is a a standard for 2G networks that transmit mobile voice and data services.

[PPP](https://en.wikipedia.org/wiki/Point-to-Point_Protocol) - Point to Point protocol is a standard (old) for connection a computer to a network through a serial link. One way to connect the FONA to a network.

[APN](https://en.wikipedia.org/wiki/Access_Point_Name) - Access Point Name is the name used to identify the gateway between a GPSR network and the internet. 

[SSL/TLS](https://en.wikipedia.org/wiki/Transport_Layer_Security) - Secure Socket Layer / Transport Layer Security. 

[HTTP](https://en.wikipedia.org/wiki/Hypertext_Transfer_Protocol) - Hypertext Transfer Protocol. 

[TCP](https://en.wikipedia.org/wiki/Transmission_Control_Protocol) -  Transmission Control Protocol. This protocol ensures that transmitted data packets are reliable, ordered, and error-checked upon delivery.

CRLF - carriage return (Ascii 13 \r | 0x1A | $1A) required to send at end of http request. Also needed for AT commands.

LF - line feed (Ascii 10 \n | 0x0D | $0D) required to send at end of http request. Also needed for AT commands.

# Adafruit Fona

**[The GitHub Libraries for the FONA](https://github.com/adafruit/Adafruit_FONA)**

**[AT command set for FONA](https://cdn-shop.adafruit.com/datasheets/SIMCOM_SIM5320_ATC_EN_V2.02.pdf)**

The Adafruit Fona comes in a [2G](https://learn.adafruit.com/adafruit-fona-808-cellular-plus-gps-shield-for-arduino) and [3G](https://learn.adafruit.com/adafruit-fona-3g-cellular-gps-breakout/overview) version. Currently we only have 2G cards, but both 2G and 3G versions, 4 units of 808's and 2 units of 3g according to the inventory sheet. There are some differences between the two units that need to be noted. The 808 version can **only** use a passive GPS antenna and not the active ones we have. The 3G version can use the active antenna, but you have to solder a jumper across the bias pin on it. It also has less support from Adafruit in their libraries (SMS not working for 3G 11/13/16). Both of the fona cellular shields that we use have capabilities for GPS and an all-in-one cellular phone module with that lets you add location-tracking, voice, text, SMS and data. If using a fona with the node, there is no need for the secondary GPS unit that is currently on board. The FONA is powered by the external Lipoly battery and will not operate without one attached no matter if it is being charged by the USB Cable. Has the capabilities for an external mic and speakers. 

### Important Notes

You will have to solder the pins onto the FONA. Follow [this](https://learn.adafruit.com/adafruit-fona-3g-cellular-gps-breakout/assembly) guide for tips on assembling the unit. For how to solder, read this [link](https://learn.sparkfun.com/tutorials/how-to-solder---through-hole-soldering).

**Passive GPS antenna only with the 808. Active antenna with the 3G unit only after bridging the bias pin.**

**You will also need some required accessories to make FONA 3G work**

* [SIM Card](https://learn.adafruit.com/assets/27326) - A 2G or 3G Mini SIM card
* [Lipoly Battery](https://www.adafruit.com/product/258) - 500mAh or larger
* MicroUSB cable for charging the battery and communicating with the module over USB
* [External uFL GSM Antenna](https://www.adafruit.com/product/1858) - If you want to us an SMA antenna - a uFL to SMA [adapter cable](https://www.adafruit.com/product/851).
* [External Active GPS Antenna](https://www.adafruit.com/product/960) (needs a uFL to SMA adapter too) 
* TRRS 4-Pole Headset - Only if you are looking to make phone calls.

## Pinout Explanations

This is for the 3g version, but the 808 is very [similar](https://learn.adafruit.com/adafruit-fona-808-cellular-plus-gps-shield-for-arduino/pinouts)

![Pinouts](https://github.gatech.edu/storage/user/5026/files/3579bdd4-b0c1-11e6-9cd1-72638b2fa1ba)

These pins are all 3-5V input safe and if they are an output, the logic level is whatever Vio is set to.

Tie Key and ground together, bat and vio to 3-5v. 

* **Vio** - THIS IS THE MOST IMPORTANT PIN! This is the pin that you MUST drive with an external voltage from 3V-5V to set the logic level converter. The converter also buffers the indicator LEDs so NOTHING will appear to work unless this pin is powered! You should set the voltage to whatever voltage your microcontroller uses for logic. A 5V micro (like Arduino) should have it be 5V, a 3V logic micro should set it to 3V.
* **Key** - This is also a super important pin (but not as important as Vio). This is the power on/off indicator. Its also tied to the button in the top left. Tie this pin to ground for 3 to 5 seconds to turn the module on or off. It's not a level signal so it isn't like "low is off, high is on" - instead you must pulse it for ~5 seconds to turn off/on. The module comes by default off. Tie this permanently to ground if you never want your micro to turn off the FONA for power saving
* **5V** - this is the USB 5V from the microUSB connector when its in and powered. Good if you need to know when the microUSB is plugged in and/or want to recharge the battery from an external plug.
* **PS** - this is the Power Status pin. It is low when the module is off and high when the module has power. If you're using the Key button or pin, you can monitor this pad to see when the module's booted up. This is tied to the Pwr LED too.
* **NS** - this is the Network Status pin. It lights up/blinks to signal the current status of the module. This is also tied to the Net LED so for more detail see the LEDs section below.
* **Reset** - this is module hard reset pin. By default it has a high pull-up (module not in reset). If you absolutely got the module in a bad space, toggle this pin low for 100ms to perform a hard reset.
* **RX & TX** - OK now that I made you read all that you can actually use the UART pins. The module uses UART to send and receive commands and data. These pins are auto-baud so whatever baud rate you send "AT" after reset or boot is the baud rate is used. RX is into the module, TX is out of the module.
* **RTSin** - this is the hardware flow control pin. If you turn on flow control on the FONA you can use this pin to stop and start data transfer from the FONA 3G to your microcontroller
* **CTSout** - this is the hardware flow control pin. If you turn on flow control on the FONA you can use this pin to determine when the FONA 3G's serial buffer is full and you should stop and start data transfer to the FONA 3G from your microcontroller
* **DTR** - this is a hardware flow control pin, it can be used with the FONA 3G to hang up calls, control data/command mode for TCP/IP, ec.
* **RI** - this is the Ring Indicator. It is basically the 'interrupt' out pin from the module. It is by default high and can be configured to go low when a call is received. It can also be configured to go low when an SMS is received.
* **SPK+ and -** : This is for connecting an external 8 ohm speaker. The two pins are differential so they don't have output DC blocking capacitors. You cannot connect this to a stereo, powered speakers or other non-differential amplifier without adding a 100uF+ blocking cap in series to the + pin and then not using the - pin. Instead, your amp should use GND for the - reference
* **MIC + and -**: this is for connecting an external electret microphone, it will bias the mic with 2V. Most electrets will work just fine. No extra circuitry is required for the mic such as a biaser or amplifier, just wire it up directly!


## FONA Basics

To communicate with the FONA devices for testing or for implementation of features, you will need to be able to communicate with it over serial. There are several ways to do this. For the most basic tests, you can use the CP2102 serial to USB interface board that we have in the lab. You can find the drivers for it [here](http://www.silabs.com/products/mcu/pages/usbtouartbridgevcpdrivers.aspx). Here is a picture of it and how it is wired up to the FONA. The TXO pin on the CP2102 is wired to the RX (receive) pin on the FONA and the RXI pin on the CP2102 is wired to the TX (transmit) pin on the FONA. 

![CP2102](https://github.gatech.edu/storage/user/5026/files/8ca5d802-b0cd-11e6-9d84-b01d3f2a058c)

![Fona Connections](https://github.gatech.edu/storage/user/5026/files/a7549f1c-b0cd-11e6-805d-0558aeaec7d0)

Note that in this picture, although there is a cord connected to VDD it is not functional. The CP2102 boards in the lab have a pad on the back that needs to be soldered to either connect 5v or 3.3v to the output of the VDD pin, so the FONA was powered from the zedboard rail in the lab. 

Here is a link to the [things](https://learn.adafruit.com/adafruit-fona-mini-gsm-gprs-cellular-phone-module/wiring-to-usb) you can check with a direct serial connection to your computer. You will need a program to initiate a serial connection. I use either [putty](http://www.putty.org/) or tera term for connecting to the FONA. You can find the COM port under the device manager with a windows connection or [here](https://github.gatech.edu/llerner3/vip/wiki/Shell-Scripts#minicom-examples) for linux. The baud rate is 115200.  

Trying to do anything than issue more than a few commands will necessitate hooking the FONA up to a arduino. I followed [these](https://learn.adafruit.com/adafruit-fona-mini-gsm-gprs-cellular-phone-module/wiring) instructions exactly with a nano from the lab and it worked correctly. Some things to note are:

1. The blue LED is for power
1. The flashing red LED is for the network connection
1. The yellow/green LED is for the battery power status
1. Tie the KEY pin to GND (for testing purposes)
1. Connect VIO to 5v for working with the nano or device will not turn on

Download the Arduino sketch [software](https://www.arduino.cc/en/Main/Software) and clone [The GitHub Libraries for the FONA](https://github.com/adafruit/Adafruit_FONA). Extract the libraries to C:/users/"name"/documents/Arduino/libraries. Next, add URL's for board support by going to file -> preferences -> Additional Boards Manager URLs. This should be the link you need to add: 

>https://adafruit.github.io/arduino-board-index/package_adafruit_index.json

Then go to tools/board/Board Support Manager -> filter by contributed -> click on install for each one. If you are using windows, make sure to download the [drivers](https://learn.adafruit.com/adafruit-arduino-ide-setup/arduino-1-dot-0-x-ide?view=all#windows-setup). Check here for [full details](https://learn.adafruit.com/adafruit-arduino-ide-setup/arduino-1-dot-0-x-ide?view=all) and setup instructions. 

If you have done everything correctly, you should now be able to load the fona test to the nano.

![fona test](https://github.gatech.edu/storage/user/5026/files/0f3598c2-b0cc-11e6-8e94-124ae1e1783e)

This will allow you to test a number of options.

![options](https://github.gatech.edu/storage/user/5026/files/76fdd940-ac37-11e6-822d-b35b932f45ef)

## SSL on FONA

**SSL commands are written for both the 808 and 3G FONA's. Need to be tested (11/25/2016)**

The pdf's that this portion of the guide is referencing will be linked to in the bottom of the page. The general flow is as follows, yet **still needs to be tested (11/25/2016)**:

* Generate the client side certificate from the VIP lab using [these](https://github.gatech.edu/llerner3/vip/wiki/Creating-SSL-TLS-Certificates-for-New-Hosts) instructions. The SIMCOM modules need to be loaded with .der files. To convert from .pem to .der (binary certificate) in OpenSSL use x509 tool and the following commands (from open ssl pdf linked in references):

```
openssl x509 -inform PEM -in fd.pem -outform DER -out fd.der     #cert pem -> der. Syntax is the same for key but cmd is RSA
```  

* Run the commands to load the certificate onto the unit (3G supports this according to manual, 808 may. Both need testing). 

```
//Commands for 808 SSL certificate
AT+FSCREATE=C:\user\henry_ssl.crt"           //Create sertificate file on FS
AT+FSWRITE=C:\user\henry_ssl.crt,01196,10"   //Write file to FS
AT+SSLSETCERT="C:\user\henry_ssl.crt",""     //Import certificate file. 
```

```
//Commands for 3G SSL certificate
AT+CERTIDOWN="mycert.der",753"         //Create certificate file on module, second input is the number of bytes of file       
```

* Have the unit run the commands to open up a TCP connection using SSL

```
// Commands for 808 TCP
// We know we are registered with GSM network as that was taken care of in setup, so 
// no need to call AT+CPIN (PASSWORD), AT+CSQ (RECEIVED SIGNAL STRENGTH), AT+CREG? (CHECK REGISTRATION),
// OR AT+CGATT? (GPRS STATUS) 

AT+CIPSHUT                             //Make sure there are no old connections
AT+CIPMUX=0                            //selects TCIP connection mode and n=0 means single connection       
//Default is non-transparent mode, otherwise would need to call AT+CIPMODE=0      
AT+CGACT                               //check attach status
AT+CGATT=1                             //attach to the network
AT+CSTT="wholesale"                    //start task and set APN (apn may be optional. Here for redundancy)
AT+CIICR                               //Bring up wireless connection with GPRS
//This changes the state of the modem to IP START. 
AT+CIFSR                               //Get local IP address
AT+CIPSTATUS                           //Get status of IP connection
AT+CIPSSL=1                            //Set TCP to use SSL function
AT+CIPSTART="TCP","107.128.190.137","7"//Start TCP connection at IP address and port #
AT+CIPSEND                             //Initiates the sending of data. Will return a >
//write function here that sends data
0x1a"                                  //required to send (0x1a)at end of data to send. If sucessful, will return SEND OK
AT+CIPCLOSE                            //To close connection 
```

```
// Commands for 3G TCP
// We know we are registered with GSM network as that was taken care of in setup, so 
// no need to call, AT+CSQ (RECEIVED SIGNAL STRENGTH), AT+CREG? (CHECK REGISTRATION), AT+CPSI? (UE system info),
// (OR AT+CGATT? (GPRS STATUS) 
AT+CCHSTOP"                                  //Make sure there are no old connections
AT+CCHSTART"                                 //Open common channel stack (TCP/UDP)
AT+CSSLCA=0,"ca_cert.der""                   //Set the CA *point to right location*
AT+CSSLCERT="client_cert.der",0"             //Set the client certificate
AT+CSSLKEY="client_key.der""                 //Set the Client Key
AT+CSSLLOADCK                                //Load the CA/certificate/key files
AT+CCHOPEN=0,"www.servername.com",<port#>,2" //Connect to the server, =session id, host, port, channel type (2=SSL v3.0/TLSv 1.0 client), bind port (local port for channel)
AT+CIPSEND=0                                 //Setup sending to the server, 0 is the connection number, with length field empty just send data and end with (0x1A)
//function to send data to the server
0x1A                                         //required end of message tag
AT+CCHSTOP                                   //Stop Common channel stack
```
   

The next step is to implement SSL on the FONA device. 

[Tutorial](https://github.com/OLIMEX/OLIMEXINO-NANO-GSM/tree/master/SOFTWARE/SIM800H%20FIRMWARE%20UPDATES) for flashing the firmware on the FONA device. [Another](https://forums.adafruit.com/viewtopic.php?f=54&t=106094&p=531037&hilit=ssl#p531037) for SSL.  May be required for SSL support. [Post](https://forums.adafruit.com/viewtopic.php?f=19&t=59358) that talks about SSL on FONA 800 series. 

[Potentially](https://github.com/esp8266/Arduino/issues/43) useful discussion on how SSL is handled on Arduino.

[Discussion](http://electronics.stackexchange.com/questions/10405/ssl-from-a-microcontroller) on micro-controller SSL.

[Client and Server Code](http://simplestcodings.blogspot.com.br/2010/08/secure-server-client-using-openssl-in-c.html) to use open ssl in C



## GPS and Geo Fencing

**[Here](https://learn.adafruit.com/geofencing-with-the-fona-808-and-adafruit-io/)** is the tutorial that the current geo fencing sketch is based off of. 

**The distance formula is currently returning incorrect values for the node allowed distance. Need to get passive antenna and see if that is issue. Script also needs to be updated to log location to the server when the alarm mode is triggered. Current GPS needs to be phased out in threaded_poll.py and new GPS scheme needs to be called. (11/25/2015)**

**Must have passive antenna with 808. Must bridge bias pad to use active with 3G**

In order to test the basic functionality of the GPS system, a geo fencing script was enabled. The GPS unit currently being used with the project will become redundant by the FONA 808, therefore it is important to ensure that the FONA’s GPS module works correctly. Because the FONA has GPS and communication capabilities already built in, enabling geo-fencing is a relatively simple task. The idea behind geo-fencing is that one can establish a geographic boundary in which your device is allowed to operate. If the device is moved outside of the boundary by someone then the system is programmed to send an alert. Currently the FONA 808 is set up to accept input latitude and longitude coordinates, which is the location it will be placed. A distance is then set up centered around those coordinates which it will not be allowed to go outside of. This distance is calculated using the Haversine formula, which gives the distance from two latitude and longitude points taking into consideration the sphere of the earth. If the unit is removed from its allowed zone of operation, then it is setup to send a text message to a pre-arranged number along with a message that can be configured individually for each node. For the full code, please refer to the geo fencing script in the baseline design under vip/fpga/sw/apps. 

To initialize the GPS functionality on the SIMCOM units:

```
AT+CGATT=1                              // Enable GPRS
AT+CGPS=1                               // Enable GPS
AT+CSQ                                  // Check signal strength
```

Refer to Adafruit_FONA.cpp for more specific commands on GPS.

## Working with the Zedboard 

For information on connecting serial devices to the zedboard, please refer to the [GPS](https://github.gatech.edu/llerner3/vip/wiki/%5Bv1.0%5D-GPS-Integration) integration page or the associated [issue](https://github.gatech.edu/llerner3/vip/issues/116). 

The Zedboard currently has UART set up on the MIO pins 14 and 15. Those correspond to JE9 and JE10 on the zedboard PMOD. When connecting the FONA to the zedboard note that MIO14 = JE9 = Zedboard RX= Fona TX and MIO15 = JE10 = Zedbaoard TX = FONA RX. Refer to picture below for location of JE9 and JE10. 

![chipkit_pmod_connector](https://github.gatech.edu/storage/user/5026/files/a02c17c4-955c-11e6-9c5e-45e63ee65a3a)

Since the FONA models that we have contain onboard GPS units, it can replace the GPS module that is currently on the board. The MIO is directly connected to the processor on the zedboard, so when hooking up the RX and TX pins to the board correctly, the processor should automatically recognize it as a serial connection and act accordingly. 

Libraries for the FONA should be added to the baseline design under vip/fpga/sw/apps. After adding the files to the design and then running the [build script](https://github.gatech.edu/llerner3/vip/wiki/Shell-Scripts#using-the-build-script) it should automatically include them or you can manually copy them to the correct location on an already built project. 

## FONA and Raspberry PI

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

# ATT IOT

**Firmware Issue in ATT Kits File has been re-released. Needs Testing 11/22/16**

**ATT has still not released the AT command set reference manual for the WNC M14A2A 11/22/2016 update with link when released**

**[Code](https://developer.mbed.org/teams/Avnet/code/) for all examples implemented on the board by Avnet.**

As a sponsor of the project, ATT has donated some of their brand new [ATT IOT](http://cloudconnectkits.org/product/att-cellular-iot-starter-kit) kits to us for implementation in the sensor nodes. The main purpose of these kits is to export sensor data into the cloud via cellular networks. To this end they have designed two programs: flow and M2X to make this goal achievable in a drag and drop internet interface. We will not be using these programs for the purposes of our project and they are **not** required to use the MBED or cellular shield. Instead we will be programming the MBED device through their [IDE](https://developer.mbed.org/compiler). In the future we will want to implement something like [this](https://docs.mbed.com/docs/mbed-os-handbook/en/5.1/dev_tools/cli/) if we want to keep the MBED unit. 

Another compelling reason to use the kits are that the WNC M14A2A cellular shield uses an arduino R3 expansion slot. While we can implement the MBED and shield, putting it on Security and Trust's [Arty Board](https://github.gatech.edu/llerner3/vip/wiki/SerDes-Integration-into-the-Arty-Baseline) is a space saving and optimal solution. There are also various [sensors](Ideas-for-New-Sensor-Integration#Low-Hanging-Fruit) that could be easily implemented using this unit. 

## Kit Contents

* NXP K64F Freedom Board (Accelerometer and magnetometer onboard)
* Avnet M14A2A Cellular Shield - Micro Sim card slot (Not compatible with FONA Ting Cards)
* AT&T IoT SIM (We currently have unlimited data)
* Two Pulse LTE Stealth Blade Antennas - SB698SMA3
* Two micro-USB Cables 
* 5V AC/DC USB Power Supply 
* Quick Start Card
* Downloadable Tutorials and Documentation

This is a general reference for the setup of the software in the ATT IOT board. 

![IOTsetup](https://github.gatech.edu/storage/user/5026/files/10ee0744-b0c2-11e6-956f-eff6537b892b)

This is the setup of the WNC Controller class. It is a drop in replacement for the MBED ethernet class. It also currently needs to be setup for how to deal with internal failures of the modem. Refer to the read me of the WNCcontroller class for more details on what is needed to be done.

![WNCcontroller](https://github.gatech.edu/storage/user/5026/files/46a9d0e4-b0c1-11e6-8c46-140878facde8)

## Working with the Kit

### The basics

**Note that there is a dedicated data and power cord in the IOT kit. Mixing the two will have poor results**

The first step in working with the ATT IOT kit is to update the firmware following this [guide](https://developer.mbed.org/handbook/Firmware-FRDM-K64F)

After the correct firmware has been loaded onto the MBED and the unit is assembled, clone the [Avnet libraries](https://developer.mbed.org/teams/Avnet/) into your MBED complier. For a basic tutorial and check to ensure that the unit is working correctly, use [this](https://developer.mbed.org/teams/Avnet/code/Avnet_ATT_Cellular_IOT/) code and follow [this](http://cloudconnectkits.org/system/files/MasterMakerFaire.pdf) guide. Set up the flow and m2x accounts as they are free and follow the steps. 

After these steps are done, compile your code and load it onto the board. Make sure you have the appropriate device selected when you compile.

![correct_board](https://github.gatech.edu/storage/user/5026/files/4cc6709a-b0c1-11e6-9de9-e39ea13f0f83)

![compile](https://github.gatech.edu/storage/user/5026/files/47681df6-b0c1-11e6-8fcf-e0fde9dec0ab)

You should be able to see data going to your flow project when you connect to the unit with a serial terminal. 

[Instructions](https://developer.mbed.org/handbook/Terminals) for setting up your terminal. Use minicom for linux or [tera term](http://download.cnet.com/Tera-Term/3000-20432_4-75766675.html) for windows.

After installing tera term, go to setup and change receive to LF. This MBED also needs the baud set to 115200

![tera_term_setup](https://github.gatech.edu/storage/user/5026/files/593840ba-b0c1-11e6-9d51-62c86feedbb3)

Results after you follow the instructions and boot the MBED. The device is checking for the sensors, getting their data, converting it into JSON format, and sending the data to the provided location.

![att first startup](https://github.gatech.edu/storage/user/5026/files/ff04e6bc-962a-11e6-83ba-de88406912a4)

If you want to change where the unit is sending information, this is the location of the parameters you will need to change to enable that. 

![things to change](https://github.gatech.edu/storage/user/5026/files/091a8c7e-962b-11e6-8182-3b4e05b2532d)

### Sending Data to the Server

To use the MBED and shield with this project, we need to do several things. We would like to change where the unit is sending its information. The current location for data transfer is to:

    techcities.vip.gatech.edu

However, clients attempting to connect without a valid SSL certificate will be rejected. This means that to use the MBED device in this project we will need to implement SSL. For information on SSL and HTTP connections, please refer to this [section](3G-Integration#ssl-and-http). For information on how the server is set up refer to [this guide](Creating-SSL-TLS-Certificates-for-New-Hosts). 

In the code there are several things that will need to be set up based on how the techcities server is set up. The two main points are:

enable the correct SSL version

program the unit with the client certificate, trusted server certificate, and key file

The trusted server certificate is hard coded into the unit in main.cpp

![trusted_cert_change](https://github.gatech.edu/storage/user/5026/files/59e6cc98-b0c1-11e6-8ff8-05708aa0017e)

There is no completed tutorial from ATT on SSL as of this moment (11/13/2016), there is [one](https://developer.mbed.org/teams/Avnet/code/WNCInterface_tls_client_example/) in production. Although it is possible to implement this ourselves (and substantial time was spent looking into it), it would be an extremely difficult task. Therefore, further implementation of the ATT 3G unit will be suspended until the firmware issue is resolved and the TLS example project is finished. 

**Even when tutorial is complete, it will not be all that is required. Please read [this](https://docs.mbed.com/docs/mbed-os-handbook/en/5.2/advanced/tls_porting/) for more information**

## ARTY Baseline

In order to save space in the box and still have the required functionality, there will be a need to migrate the WNC cellular shield from the MBED unit to the arty board. There should be an arty baseline in the code repo shortly to work from, but these are the steps to build your own. [Here](https://reference.digilentinc.com/learn/programmable-logic/tutorials/arty-base-system-design/start) is the reference where all of this came from.

Need to have Vivado 2015.4 or later installed along with the SDK. 

Download and install the ARTY board support files in Vivado. [Guide](https://reference.digilentinc.com/learn/software/tutorials/vivado-board-files/start?redirect=1) [Files](https://reference.digilentinc.com/_media/arty/arty_bsd_tutorial.zip)

After opening Vivado, open the BSD tcl script to import and create the project.

Validate and save block design.

Create HDL system wrapper.

Run design synthesis and implementation.

Generate bitstream.

Export Hardware design (including bitstream) to SDK.

Launch SDK and program to the board.

Although we can load and OS on the arty board, this will most likely not be done as it will eliminate some desired functionality. This means that some sort of polling system will need to be implemented to work with the cellular shield. A likely jumping off point for this will be the file located at "project name"/source/software/arty_baseline_app/src/sketch.c

For more tutorials with the arty board:

> https://reference.digilentinc.com/learn/programmable-logic/tutorials/start#arty


# SSL and HTTP

## SSL

This is a quick reference and is not meant to cover the topic in depth. Check the resources section for more details.

SSL is a protocol that works on top of TCP. The connection from the client to a server is established via a TCP connection and the handshake is started. 

Overview of the handshake:

* client initiates handshake. 
* The client initiates a connection with the server and sends its wishes for version of SSL/cipher suites/compression to use during communication. It also sends its certificate (if applicable)
* server sends back to client actual SSL version/cipher suite/compression that will be used during the connection, as well as the server's certificate 
* The client establishes trust by trusting certificate itself or certificate authority that signed the server's certificate
* A key is exchanged allowing symmetric encryption. Client sends encrypted message, server decrypts message and sends it back to client as verification.
* The handshake is completed.

The client, in our case, is a node and the server is techcities. 

## HTTP

This is a quick reference and is not meant to cover the topic in depth. Check the resources section for more details.

For information on setting up a simple HTTP server using an MBED, please reference [this tutorial](https://developer.mbed.org/cookbook/HTTP-Server)

The HTTP protocol has a few unique characteristics, it is connection less, so after sending a http request, the client disconnect and waits for a response. It is media independent. It is stateless, so the client nor server retains information between different requests. 

There are four main options of interest to us for making a http call. You can:

Get - to get a resource from a server. Should not change anything on the server
Post - to update a resource. Can change the status of an application on the server. 
Put - to send data to the server
Delete - to request that the server delete a resource

Data transferred from the network level goes to the transport layer (TCP/UDP). This ensures reliable transmission of the data. It then goes to the application layer (http). 

## References

### References and Downloads FONA

> The following were pdf's that were difficult to locate, but were very useful for the FONA

* [OpenSSl cookbook](doc/general_design/openssl-cookbook.pdf)
* [800 series SSL note v1.01](doc/general_design/sim800_series_ssl_application_note_v1.01.pdf)
* [800 series SSL note v1.00](doc/general_design/SIM800+Series_SSL_Application+Note_V1.00.pdf)
* [800 series TCPIP note v1.01](doc/general_design/SIM800+Series_TCPIP_Application+Note_V1.01.pdf)
* [3G series SSL note v1.10](doc/general_design/simcom_3g_ssl_application_note_v1.10.pdf)

> [Website](http://m2msupport.net/) that has a great tool for modem testing and a awesome database of modem commands. 

>[These](https://learn.adafruit.com/adafruit-fona-3g-cellular-gps-breakout/downloads) are the datasheets for the cell module on the FONA 3G along with schematics etc.

>[Forums](https://forums.adafruit.com/viewforum.php?f=54&sid=a2ecaa5139090339faaa5e9ae34945a8) for working with the FONA units.

>[Here](https://learn.adafruit.com/adafruit-fona-3g-cellular-gps-breakout/faqs) are the FAQ's for this unit.

>[Tutorial](https://learn.adafruit.com/fona-tethering-to-raspberry-pi-or-beaglebone-black/overview) for working with the FONA

> [Old](http://linksprite.com/wiki/index.php5?title=3G_%2B_GPS_Shield_for_Arduino#Introduction) yet good code for working with arduinos and networking functions.

> [Simple](http://www.instructables.com/id/How-to-make-a-Mobile-Cellular-Location-Logger-with/?ALLSTEPS) geo fencing tutorial

> [Tutorial](https://learn.adafruit.com/geofencing-with-the-fona-808-and-adafruit-io/) which current geo fencing scheme is mostly implemented from. 

### References and Downloads ATT IOT

> [Avnet Documentation](http://cloudconnectkits.org/product/att-cellular-iot-starter-kit) - contains all manuals and getting started guides.

> [Avnet Libraries](https://developer.mbed.org/teams/Avnet/)

> [FRDM-K64F](https://developer.mbed.org/platforms/FRDM-K64F/) - Overview of the MBED device in the kit

> [Old Repo](https://developer.mbed.org/users/JMF/code/Avnet_ATT_Cellular_IOT/) of code for ATT IOT kits. Useful for a more basic example of device.

> [Another Repo](https://github.com/jflynn129?tab=repositories)

> [Arty](https://reference.digilentinc.com/learn/programmable-logic/tutorials/arty-base-system-design/start) board baseline design instructions.

### References and Downloads SSL

> [Qualitative Overview](http://security.stackexchange.com/questions/20803/how-does-ssl-tls-work) of what SSL is and what it does.

> [Basics](https://www.tutorialspoint.com//security_testing/https_protocol_basics.htm) of HTTPS.

> [Certificate](https://www.digicert.com/ssl.htm) overview and importance. 

### References and Downloads HTTP

> ["Quick" Guide](https://www.tutorialspoint.com/http/http_quick_guide.htm) that breaks down HTTP and gives examples of correct formatting

> [Guide](https://developer.mbed.org/cookbook/HTTP-Server) to setting up a simple http server on a MBED to test networking functions. 