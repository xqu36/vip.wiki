# Overview

The Pedestrian Aux Box makes use of Sonar and IR sensors to pick up distance information at a short range, which is used to calculate the number of pedestrians walking past the box. It transmits this data using an NRF24L01, which can then be recieved by another node with an NRF. 

# Physical Construction

## Components:

Arduino Nano  
Sonar Sensor: HRXL - MaxSonar - WR ([datasheet](https://www.maxbotix.com/documents/HRXL-MaxSonar-WR_Datasheet.pdf))  
IR Sensor: Sharp GP2Y0A710K0F ([datasheet](https://cdn-shop.adafruit.com/datasheets/gp2y0a710k.pdf))  
NRF24L01  
Battery Pack (6.6V)  

## Assembly

![Front](https://i.imgur.com/MmhPqOD.png)  
![Inside](https://i.imgur.com/et1Nmob.png)  
![Back](https://i.imgur.com/Vx4lOT4.png)

The physical box was constructed using a plastic case with a clear plastic cover. Holes were drilled in the front for the sonar, and in the back to attach the mounting brace. These were plugged with silicone to prevent water leakage. The base plate was cut from clear plastic and holes were drilled in order to attach it to the inside of the casing. Velcro was used to attach the breadboard and IR sensor to the base plate, and the sonar is screwed into the hole in the front cover. The IR was positioned vertically using pieces of foam and velcro, as is suggested in the datasheet. 

## Wiring

![Pinout Diagram](https://i.imgur.com/aj9wfCd.png?1)  
[Pinout Diagram Link](https://i.imgur.com/aj9wfCd.png?1)

### Notes:
The IR Sensor has 2 ground pins and 2 Vcc pins, only one of each has to be used.  
The Sonar needs 5V, not 3.3V.  
Use the guide on the Wireless Communications Wiki Page for more detailed information on wiring the NRF24L01.

# Arduino Code

The code for using the NRF's for transmission and reception was based off of the code found on the [Wireless Communication page](https://github.gatech.edu/llerner3/vip/wiki/Wireless-Communication).

## Transmission Code

You will need to download this library and import it into your arduino IDE:

> https://github.com/nRF24/RF24

Begin with including these libraries and making initializations:  

```c++
#include <nRF24L01.h>
#include <printf.h>
#include <RF24.h>
#include <RF24_config.h>
#include <Timer.h>

//ce, csn pins
RF24 radio(9,10);
//analog in pin
int sonarPin = A1;
double sonarValue = 0;
int IRPin = A2;
int IRValue = 0;
double count = 0;
int sonarcheck = 0;
int ircheck = 0;
Timer t;
```

After including the libraries, the following line sets the radio pins to communicate with the NRF. The analog pins for the sonar and IR are also defined, and variables initialized. Lastly, we initialize the timer called t.

```c++
const uint64_t pipes[2]={0xE8E8F0F0E1LL, 0xF0F0F0F0E1LL};

static char outstr[32];
```

Here we set up the radio pipes, which specify the channel that the NRF is sending information. There are actually 2 pipes here in case you want to send and recieve data with the NRF, but for this case we will only be using one pipe. The pipe you recieve data with has to be the same as the sending one.

From Wireless Communication: 
>It is important to note that the pipes have an additional "LL" at the end of them. This is to indicate [type long long](https://arduino.stackexchange.com/questions/2946/nrf24l01-pipe-question). It will be dropped after converting, but it is important that everything before it match the pipes you input to the RPI receiving program.

Now we will set up the radio parameters and also choose how often to call the timer, which will determine how often we send data.

```c++
void setup() {
  Serial.begin(9600);
  radio.begin();
  printf_begin();
  radio.setDataRate(RF24_1MBPS);
  radio.setPALevel(RF24_PA_MAX);
  radio.setChannel(0x76);
  radio.openWritingPipe(pipes[1]);
  radio.enableDynamicPayloads();
  radio.powerUp();
  radio.printDetails();
  t.every(10000, sendToNano);
}
```
The radio channel, pipe, and enabling of dynamic payloads must match that of the receiver.  
Next, we will write the actual code that sends the data. 

```c++
void sendToNano() {
  radio.write(&outstr, sizeof(outstr));
  Serial.println(outstr);
  count=0;
}
```
This takes outstr (to which we will later assign values) and sends it to the NRF to transmit. A serial print line is included for debugging. The count is also reset to 0, so every time we send data, the pedestrian count goes down to 0.

Next, in the loop, we will actually read the values from the sensors and use this data to determine if a pedestrian has passed our field of view.

```c++
void loop() {

  sonarValue = analogRead(sonarPin);
  Serial.println(sonarValue);
  sonarcheck = 0;
  if (sonarValue < 200 && sonarValue>10){
    sonarcheck=1;
  }
  
  IRValue = analogRead(IRPin);
  Serial.println(IRValue);
  ircheck = 0;
  if (IRValue < 400 && IRValue > 20){
    ircheck = 1;
  }
  
  if (sonarcheck || ircheck){
    count++;
  }

  dtostrf(count,3,0,outstr);
  delay(500);
  t.update();
  
}
```
These codes first read the values from the sensors and store them in sonarValue and IRValue, respectively. I then use thresholds which are approximately within pedestrian range. If they are hit, the check variables should be set to 1 which will trigger the pedestrian count to increase by one. There is then a delay of .5 seconds (This determines how often we check for pedestrians. Then, t.update() is called to keep track of if it's time to send the count or not.

### Needed Improvements

The numeric thresholds were only set by guessing and checking the output values. More work needs to go into translating the Analog values from these sensors into actual units of distance, and setting less arbitrary thresholds. Also consider exploring the use of the other signal pins on the sonar. The datasheets should help you calculate the actual distances from the values coming out of the sensors.

Checking every .5 seconds for a pedestrian is somewhat of a duct tape fix to the problem at hand. In the future, a better algorithm should be used. It should be able to tell if someone is standing in front of the box as opposed to multiple people walking by. Consider setting a flag if the distance value decreases by a certain amount, and then increasing count when the distance goes back to normal. Another option would be to use a moving average algorithm.

Still, certain thresholds are hard to determine unless you actually take the box outside and find them experimentally. With access to the testing site, we could even determine the distance of a pedestrian on the sidewalk versus a car on the street and have separate counts for cars and people.

## Receiver Code
```c++
#include <nRF24L01.h>
#include <printf.h>
#include <RF24.h>
#include <RF24_config.h>

//ce, csn pins
RF24 radio(9,10);

const uint64_t pipes[2]={0xE8E8F0F0E1LL, 0xF0F0F0F0E1LL};

static char outstr[32];

void setup() {
  Serial.begin(9600);
  radio.begin();
  printf_begin();
  radio.setDataRate(RF24_1MBPS);
  radio.setPALevel(RF24_PA_MIN);
  radio.setChannel(0x76);
  radio.openReadingPipe(0,pipes[1]);
  radio.enableDynamicPayloads();
  radio.powerUp();
  radio.printDetails();
  radio.startListening();
  //Serial.print("setup");
  //.
  //.
  //. More code here
}
void loop() {
    if (radio.available()){
      char text[32] ="";
      radio.read(&text, sizeof(text));
      Serial.print(text);
}}
```

Many of the same radio initializations are made, similar to the transmission code. The loop polls the radio, and if data is received, will write the data to a string and serial print it. This code will just help you check, using another Arduino, that your transmitter is sending correctly. Code to save the data to file is included in the train node python script, TrainSensors.py.