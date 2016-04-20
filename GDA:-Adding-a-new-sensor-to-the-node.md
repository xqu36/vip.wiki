This guide walks you through the process of adding a new sensor to an existing box.  The steps that follow take you from initial sensor testing to writing scripts that send data to the server. Included are the code and results from testing and integrating the MB7363 ultrasonic sensor, "name of IR", and "name audio sensor". 

##Testing Sensors##

If you are able to ssh and use an r-pi, the guide for setting up and testing the sensor can be found [here](getting_started_testing_sensors).

Otherwise, the arduino uno is a microcontroller that allows fast prototyping for field-testing sensors. Click [here](https://www.arduino.cc/en/Main/Software) to download the arduino software. To wire the sensor correctly to the arduino, use the following arduino for pinout reference. 

 ![arduino_pinout](http://www.webondevices.com/wp-content/uploads/2015/06/callouts.jpg "arduino_pinout")

This is the specific layout for testing the MB7363 ultrasonic sensor:

![US_wiring](http://www.maxbotix.com/pictures/articles/HRLV-AN-Single%20sensor.jpg "US_wiring")




## Writing python scripts##


