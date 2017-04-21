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
 
# Code

***

# Data

***

# Future Work

***

# Troubleshooting

***
