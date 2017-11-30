<https://github.gatech.edu/llerner3/vip/wiki/general_design>  

# Introduction

***

This page is dedicated to the NO2 Sensing Terminal. All of the code was written with the Arduino IDE which can be downloaded at <https://www.arduino.cc/>. This node takes one reading per second and writes the data to an sd card. The node is powered currently be either Arduino USB port for serial communication or by 9V and 3V batteries. For information on the general sensing node that includes all sensors for this project see <https://github.gatech.edu/llerner3/vip/wiki/Air-Quality-Sensor-Suite>.

# Parts List

***

YH-080604 YH Series Hinged Waterproof NEMA Electrical Enclosure (8.59 x 6.59 x 5.11 in.)  
<https://www.polycase.com/yh-080604>  
Arduino Nano  
<http://www.mouser.com/ProductDetail/Arduino/ARD-NANO30NP/?qs=Vxac6xGyzPlh7in3DWNTbQ%3D%3D&gclid=Cj0KEQjwldzHBRCfg_aImKrf7N4BEiQABJTPKL652QdAVVqIMixYs9zGwikqZYxVbBA9aKvDwCWk9tcaAvYQ8P8HAQ>  
Alphasense NO2 Sensor  
<http://www.alphasense.com/index.php/products/nitrogen-dioxide/>  
Air Pump  
<https://www.co2meter.com/collections/co2-sensors/products/gas-sensor-micro-pump>  
Adafruit Sd Card Reader  
<http://www.robotshop.com/en/adafruit-microsd-card-breakout-board.html?gclid=Cj0KEQjwldzHBRCfg_aImKrf7N4BEiQABJTPKIuAMw6W4IP5NiX418TqK7eA7xhwpvNiN4NEwYQumA8aAvFD8P8HAQ>  
Adafruit ADS  
<https://www.adafruit.com/product/1085?gclid=Cj0KEQjwldzHBRCfg_aImKrf7N4BEiQABJTPKF4wbPxYhs7Nvg_JgMpW3eIDeuHHGh9AHn5SqWmzLBoaAlqs8P8HAQ>  
100nF and 10nF Capacitors  
<https://www.digikey.com/en/resources/capacitors?&WT.srch=1&gclid=Cj0KEQjwldzHBRCfg_aImKrf7N4BEiQABJTPKK1dmJau_DbuRbaZVIVHlNGXK6ppvgKYXBddaNohM4MaAj7p8P8HAQ>  
Jumper Wires  
<http://www.digikey.com/product-detail/en/825/1528-1161-ND/5353621?WT.mc_id=IQ_7595_G_pla5353621&wt.srch=1&wt.medium=cpc&WT.srch=1&gclid=Cj0KEQjwldzHBRCfg_aImKrf7N4BEiQABJTPKMT9QfZ18EM2hn-b-giH3a-Z9m3LF8r5gIH7lPgk3x0aAilZ8P8HAQ>  
Solder-less Breadboard 
<https://www.amazon.com/eBoot-Experiment-Solderless-Breadboard-400-Points/dp/B01MG5IPUX/ref=sr_1_3?ie=UTF8&qid=1492745475&sr=8-3&keywords=bread+board+solderless>  
4 x 6 in picture frame  
1-1/2 in. PVC Sch. 40 S x S Coupling (Home Depot)
Micro Sd Card  

# Assembly 

***

1. Take the 4 x 6 in picture frame and cut off the corners so it will comfortably fit in the box acting as a floor for the NO2 Sensor.  

![NOST](https://github.gatech.edu/storage/user/11400/files/01f4636a-2623-11e7-90ed-671823276fbb)

2. Glue down 3 PVC fittings equally spaced apart against the wall closest to the door hinge. I used a silicon bonding agent.  The NO2 sensor and the breadboard with its components will not fit comfortably on the same level, so we need to create a platform for the breadboard.  

3. Cut the other half of the plastic picture frame about 2 inches in width. It needs to be narrow enough to easily remove the NO2 sensor. Use an adheasive to attach it to the PVC fittings that were just placed. 

![NOST](https://github.gatech.edu/storage/user/11400/files/ae51e662-2625-11e7-9c35-fe94f97114ab)  

4. Attach an appropriate length of tubing to each end of the NO2 sensor. The pump uses a smaller tube fitting than the Alphasense device so you might have to use a step down adapter. Place the NO2 Sensor on the lower level with the pump on the higher level. This should give you some idea of where the holes need to be drilled for the intake and exhaust tubes. When connecting the pump be sure to attach the intake to the sensor. Running the air through the pump before the sensor can cause inaccurate readings. I used Velcro to hold the pump in place.

5. Drill holes in the enclosure for the intake and exhaust tubing. I found that using a 1/4 inch bit for the NO2 Sensor tube and a 11/64 inch bit for the holes works well. Thread the tubing through each hole.

![NOST](https://github.gatech.edu/storage/user/11400/files/20adf474-2628-11e7-802b-e3f3687b2f53)  

![NOST](https://github.gatech.edu/storage/user/11400/files/23ba4ab4-2628-11e7-89b3-f1e62486c31f)  

6. Assemble all the components on the breadboard. Refer to the diagram below. For Arduino Nano pin out information see the next section. 

![NOST](https://github.gatech.edu/storage/user/11400/files/77778a08-262e-11e7-94a9-be91ae54661c)  

7. Set up your Sd card so that it containes blank text files as seen below. If the sd card doesn't have these files or they are not blank no data will be written to the card.

![NOST](https://github.gatech.edu/storage/user/11400/files/86c24aba-262f-11e7-9b60-b069140f8d5c)  
 
8. Using the arduino IDE and mini USB cable upload the code to Arduino Nano. For help on uploading code to the Arduino see <https://www.arduino.cc/en/main/howto>.  

  

# Pinout For Arduino Nano

![Nano Pinout](https://github.gatech.edu/storage/user/11400/files/93a06ea6-2620-11e7-899f-7e23e7276e03)

# Algorithm

***

The Alphasense NO2 sensor uses both a working electrode and an auxilary electrode. The auxilary electrode is used to compensate for zero current. In the current code we take auxilary+ to pin A0 and WE+ to pin A1 on the ADS. The tables below expand on how the algorithm in the code works. Essentailly we just apply offsets and level shift. The offsets can be found in the packaging for the sensor.  

![](https://github.gatech.edu/storage/user/11400/files/ed2bc794-2824-11e7-9691-10727aba02d3)  
NO2 Sensor Molex Connector  

Detailed table on how to calculate particle counts from Mv inputs.  
![](https://github.gatech.edu/storage/user/11400/files/14fe8008-282b-11e7-8987-f60f8c8fa0e1  )

Typical Offset Values
![](https://github.gatech.edu/storage/user/11400/files/1b29825c-282b-11e7-80c6-f4cf9c2e1044  )

# Code

***

~~~~
// This script runs the NO2 Sensor Node (NON)
// Created April 9 2017
// Author: Justin Fricks

#include <SPI.h>
#include <SD.h>
#include <Wire.h>
#include <Adafruit_ADS1015.h>
Adafruit_ADS1115 ads; 

//Initialize Pins
  int PinA6 = A6;       //Auxilary Electrode
  int PinA7 = A7;       //Working Electrode

//Initialize Variables
  float OP1;
  float OP2;
  float Vo = 0.309;
  float WeV = 0.221;
  float AuxV = 0.227;
  float WeVo;
  float sens = .00227; //specified by packaging mV / ppb
  float AuxVo;
  float ppm1;
  float ppm2;
  float WeAux;
  unsigned long time;
  unsigned long properTime;
  unsigned long timeLimit = 43200; // time limit in secs
  bool closeFiles = 0;
const int CS = 4; // Sets chipSelect on SD breakout to pin D4 nano

File NO2SensorDataAux;
File NO2SensorDataWe;
File NO2SensorDataTime;
File NO2SensorDataAuxRaw;
File NO2SensorDataWeRaw;

void setup() {

  Serial.begin(9600); // Set buade rate to 9600
  Serial.println("Locating SD card");

   if(!SD.begin(CS)){
    Serial.println("SD Card not found or not valid!");
    return;
   }

  Serial.println("SD Card valid");
  ads.setGain(GAIN_SIXTEEN); 
  ads.begin();
  
  //Open all relevant files to write data to
  //Your SD card should have blank files with these names ready
  NO2SensorDataAux = SD.open("dataAux.txt", FILE_WRITE);
  NO2SensorDataWe = SD.open("dataWe.txt", FILE_WRITE);
  NO2SensorDataTime = SD.open("dataTime.txt", FILE_WRITE);
  NO2SensorDataAuxRaw = SD.open("dataAuxRaw.txt", FILE_WRITE);
  NO2SensorDataWeRaw = SD.open("dataWeRaw.txt", FILE_WRITE);

  //Write relevant titles on files
  NO2SensorDataAux.println("Uncorrected PPM Values: ");
  NO2SensorDataWe.println("Corrected PPM Values: ");
  NO2SensorDataTime.println("Time (s): ");
  NO2SensorDataAuxRaw.println("Raw Auxilary Electrode Values: ");
  NO2SensorDataWeRaw.println("Raw Working Electrode Values: ");
  
  delay(120); //Wait 2 minuits for sensors to warm up 

}

void loop() {

  delay(1000);    //Take 1 sample per sec

  //Fetch Auxilary and Working Electrode Values
    readADS();
  Serial.println(OP1);
  Serial.println(OP2);
  //Fetch time parameters
  time = millis();
  properTime = time / 1000; //get time in seconds

  calculation(OP1, OP2); //Calculate ppm counts

  writeSdData(OP1, OP2, ppm1, ppm2); //Store calculations to sd card

  


if(properTime > timeLimit){
  closeFiles = 1;
  closeSdCardFiles( closeFiles ); 
  Serial.println("Data Collection Complete");
  while(1){
    //wait
    //readData();
  }
}
  
}

float readADS(){
  OP1 = ads.readADC_SingleEnded(0) * (0.256/32768);
  OP2 = ads.readADC_SingleEnded(1) * (0.256/32768);
  Serial.println("Raw Readings");
//  OP1 = OP1 * 1000;
//  OP2 = OP2 * 1000;
  return OP1, OP2;
}

void closeSdCardFiles( bool closeFiles ){
  NO2SensorDataTime.close();
  NO2SensorDataAux.close();
  NO2SensorDataWe.close();
  return;
}

void readData(){
  Serial.println(NO2SensorDataTime.read());
  Serial.println(NO2SensorDataAux.read());
  Serial.println(NO2SensorDataWe.read());
  return;
}

float calculation(float OP1, float OP2){
  //Processing
  WeVo = OP1 - WeV;     //corrects reading with the offset voltage found in the second column of table 2 in doc 085-2217
  AuxVo = OP2 - AuxV;     //corrects aux reading with the same offset voltage
  ppm1 = WeVo/sens;     //non aux electrod ppm measurement, sensibility measurment found on bag of sensor
  WeAux = WeVo - AuxVo;  //corrects for drift in Aux and We probes ie OP1 and OP2
  ppm2 = abs(WeAux/sens);    //aux corrected ppm reading
  Serial.println("Calibrated PPB Reading");
  Serial.println(ppm2);
  return OP1, OP2, ppm1, ppm2;  
}

void writeSdData(float OP1,float OP2 ,float ppm1, float ppm2){
  NO2SensorDataTime.println(properTime);
  Serial.println("Time: ");
  Serial.println(properTime);
  NO2SensorDataAuxRaw.println(OP1);
  Serial.println("Raw Aux Value");
  Serial.println(OP1);
  NO2SensorDataAux.println(ppm1);
  Serial.println("Uncalibrated PPM: ");
  Serial.println(ppm1);
  NO2SensorDataWeRaw.println(OP2);
  Serial.println("Raw We Values: ");
  Serial.println(OP2);
  NO2SensorDataWe.println(ppm2);
  Serial.println("Calibrated PPM: ");
  Serial.println(ppm2);
  return;
}
~~~~
# Data

***

For the first trials of the we are looking for specific trends. The particle horizon lowers in the atmosphere at night. When transitioning from day to night we expect to see an increase in the concentration of NO2. For the first trial I did a 6 minute reading with no analog digital converter or gain.  

![](https://github.gatech.edu/storage/user/11400/files/ed6986c4-282e-11e7-84d3-1637ca07b7be)  

The noise in the firs readings is large. The bottom line shows the same signal decouples with a 100nF and 10nF capacitor. It did reduce some noise but not enough to be a solution. To further reduce the noise I added a 16-bit ADS to amplify the signal. Below is a two minute trial with the ADS.  

![NOST](https://github.gatech.edu/storage/user/11400/files/f65be128-282e-11e7-8bc0-f2bd6702f1f4)  

The ADS did reduce the noise enough to identify the trends mentioned above. I took a six hour reading from 3 AM to 9 PM. No general trend is apparent. I took a six interval running average to smooth out the data.  

![](https://github.gatech.edu/storage/user/11400/files/fce0204a-282e-11e7-9f60-f8eab0652d66)  

![](https://github.gatech.edu/storage/user/11400/files/03153f40-282f-11e7-8d57-8af97b9d56a3)  

Below are reading taken from 6 PM to 12 AM. As in the previous data no increase or decrease in concentration appears.  

![](https://github.gatech.edu/storage/user/11400/files/0b20efea-282f-11e7-8758-de0eae534733)  

After analyzing the data I have come to the conclusion that I have run the node in a failed environment. The AC in residental house does not filter air from the outside. In the next round of test I will take readings from outside.

# Future Work

* Battery operated feature for board, sensor, and pump.
* External ON/OFF switch with state indicating LED bulb.
* Solar panel for battery recharging.
* Custom PCB design or FPGA implementation.
* Implementation of humidity and temperature sensors with offset correcting algorithms. 

# Work on low Power supply/consumption


