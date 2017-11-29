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

The physical box was constructed using a plastic case with a clear plastic cover. Holes were drilled in the front for the sonar, and in the back to attach the mounting brace. These were plugged with silicone to prevent water leakage. The base plate was cut from clear plastic and holes were drilled in order to attach it to the inside of the casing. Velcro was used to attach the breadboard and IR sensor to the base plate, and the sonar is screwed into the hole in the front cover. The IR was positioned vertically using pieces of foam and velcro, as is suggested in the datasheet. 

## Wiring

![Pinout Diagram](https://i.imgur.com/aj9wfCd.png?1)  
[Pinout Diagram Link](https://i.imgur.com/aj9wfCd.png?1)

# Arduino Code


The code for using the NRF's for transmission and recieving was based off of the code found on the Wireless Communication page found here.

