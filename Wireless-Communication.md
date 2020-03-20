# Overview

The goal of using NRF24L01's is to allow researchers to easily and inexpensively release their sensor nodes into a city or to attach aux boxes to the main node. 

The NRF24L01 transmitter/receiver is well suited for this application because it is easy to use and cheap. Each transmitter/receiver is assigned an ID and only those with matching IDs will be able to communicate.

The latest code for wireless transmission of the Air Quality box sensor data can be found [here](https://github.gatech.edu/llerner3/vip/tree/VIP_Spring2017/AirQuality/Software/NO2_Node2) and the [datasheet can be found here](https://www.sparkfun.com/datasheets/Components/SMD/nRF24L01Pluss_Preliminary_Product_Specification_v1_0.pdf)

A [reference](https://sandervandevelde.wordpress.com/2016/05/30/cheap-arduino-mesh-using-rf24-radio-modules/) for future work that can be done with these devices.

The following pin wire diagram was used [with an arduino UNO](https://github.gatech.edu/storage/user/8162/files/4e336c86-b782-11e6-9f9f-69dcea973482). Here is the wiring table for use with an RPI and a NANO:

**Note that you use two different NRF's. One for each device**

|    RPI     |     NRF24L01     |     Nano     |
|------------|------------------|--------------|
|    3.3v    |      VCC         |    3.3v      |
|    GND     |      GND         |    GND       |
|   GPIO8    |      CSN         |    D10       |
|   GPIO17   |      CE          |    D9        |
|   GPIO10   |      MOSI        |    D11       |
|   GPIO11   |      SCK         |    D13       |
|   GPIO9    |      MISO        |    D12       |
|            |      IRQ         |              |

Here is a table describing where the pins are if the NRF is **Upside down, with pins on the Left hand side**. Feel the chip after giving it power. If it starts to feel hot you did it wrong and these chips are easy to destroy.

| Left Pins | Right Pins|   Big Silver thing | Antenna |
|-----------|-----------|--------------------|---------|
|   MISO    |    IRQ    |||
|   SCK     |    MOSI   |||
|   CE      |    CSN    |||
|   GND     |    VCC    |||

# Setting up RPI - Receiving 

An excellent reference video for the following steps can be found [here](https://www.youtube.com/watch?v=_68f-yp63ds&ab_channel=AlexanderBaran-Harper). 

You will need to clone this library:

```bash
git clone https://github.com/BLavery/lib_nrf24
```
After doing so, copy the lib_nrf24.py file into the directory where your nrfRecv.py script will be run. The code to accept transmission from an Arduino Nano running AQ sensors is:

```python
#!/usr/bin/python3

# nrfRecv.py - Allows a RPI connected to a NRF24L01 to receive Air Quality sensor data from the AQ nano. 

import RPi.GPIO as GPIO
from lib_nrf24 import NRF24
import time
import spidev

GPIO.setmode(GPIO.BCM)

pipes = [[0xE8, 0xE8, 0xF0, 0xF0, 0xE1], [0xF0, 0xF0, 0xF0, 0xF0, 0xE1]]    #Only need one pipe for one way receiving

radio = NRF24(GPIO, spidev.SpiDev())
radio.begin(0, 17)                                                          #SPI-0 bus (GPIO-8), Slave Select GPIO-17 

radio.setPayloadSize(32)                                                   
radio.setChannel(0x76)
radio.setDataRate(NRF24.BR_1MBPS)
radio.setPALevel(NRF24.PA_MIN)

radio.setAutoAck(True)
radio.enableDynamicPayloads()
radio.enableAckPayload()

radio.openReadingPipe(1, pipes[1])
radio.printDetails()
radio.startListening()

while True:
    #Wait until there is data to be received
    while not radio.available(0):
        time.sleep(1/100)

    receivedMessage=[]
    radio.read(receivedMessage, radio.getDynamicPayloadSize())
    print("Received: {}".format(receivedMessage))

    print("Translating Received message...")
    count=0
    labelStr=''
    valueStr=''
    for n in receivedMessage:
        if count<7:
            valueStr += chr(n)
            count += 1
        else:
            labelStr += chr(n)
            count += 1
    
    print("{}: {}".format(labelStr, valueStr))
```

To run the script use the command:

```
sudo python3 nrfRecv.py
```

It will now wait on a connection and transmission from the other RF transmitter. 

# Setting up Nano - Sending

An excellent reference video can be found [here](https://www.youtube.com/watch?v=_68f-yp63ds&ab_channel=AlexanderBaran-Harper). 

You will need to download this library and import it into your arduino IDE:

> https://github.com/nRF24/RF24

Then we need to modify the [original air quality code](https://github.gatech.edu/llerner3/vip/blob/VIP_Spring2017/AirQuality/Software/NO2_Node2/NO2_Node2.ino) to allow us to transmit the data over the NRF24L01. 

At the top we need to import some additional libraries and set some global variables:

```c++
#include <SPI.h>
#include <RF24.h>
#include <printf.h>

//ce, csn pins
RF24 radio(9,10);

const uint64_t pipes[2]={0xE8E8F0F0E1LL, 0xF0F0F0F0E1LL};

static char outstr[32];
```

It is important to note that the pipes have an additional "LL" at the end of them. This is to indicate [type long long](https://arduino.stackexchange.com/questions/2946/nrf24l01-pipe-question). It will be dropped after converting, but it is important that everything before it match the pipes you input to the RPI receiving program. 

We now need to setup the radio parameters in the setup function:

```c++
void setup() {
  Serial.begin(9600);
  radio.begin();
  printf_begin();
  radio.setDataRate(RF24_1MBPS);
  radio.setPALevel(RF24_PA_MIN);
  radio.setChannel(0x76);
  radio.openWritingPipe(pipes[1]);
  radio.enableDynamicPayloads();
  radio.powerUp();
  radio.printDetails();
  //.
  //.
  //. More code here
```
The radio channel, the pipe you chose, and enabling dynamic payloads have to be set the same as the receiving script has set up. Next, in the function loop, we need to add the actual transmission. Here we set up a label to correspond with each reading in case a packet gets dropped or they get out of sync somehow.

```c++
//transmit data wirelessly 
  char sensor[] = "NO2_SMA";
  dtostrf(NO2_SMA, 7, 2, outstr);
  strcat(outstr, sensor);
  radio.write(&outstr, sizeof(outstr));
  
  delay(100);
  
  char sensor2[] = "O3_SMA";
  dtostrf(O3_SMA, 7, 2, outstr);
  strcat(outstr, sensor2);
  radio.write(&outstr, sizeof(outstr));
```

# Mesh Network

In the future, we can use a collection of these NRF units to make a [mesh network](https://en.wikipedia.org/wiki/Wireless_mesh_network). This would allow us to form a self-organizing network that could potentially transmit information from the nodes to the servers. The basic NRF with the onboard antenna has an advertised range of 100m, with [actual reported ranges](https://hallard.me/nrf24l01-real-life-range-test/) of 30-50 meters. The NRF modules with an on board SMA antenna have advertised ranges of 1000 meters, with [actual reported ranges](http://blog.blackoise.de/2016/02/fixing-your-cheap-nrf24l01-palna-module/) of 900 meters. For more information on implementing a mesh network with these devices, please refer to the following references:

>https://github.com/nRF24 - code base

>https://tmrh20.github.io/RF24Mesh/ - code explanation 

>https://github.com/joernesdohr/RF24Mesh/tree/master/pyRF24Mesh - python wrapper for mesh network

>https://sandervandevelde.wordpress.com/2016/05/30/cheap-arduino-mesh-using-rf24-radio-modules/ - example using arduinos