# Motivation

Often times you will have to deal with sensors or modules that output data in analog voltages. Computers only deal with digital data (bits, 1s and 0s) so you need a way to convert a voltage value to bits. This is where analog to digital converters (ADCs) come in

Most processing units, like Arduinos and TI MSP430s have analog to digital converters built in, but others, like Raspberry Pis, do not. Either way, ADCs work the same way.

![alt text](images/general_design/adc_tutorial/adc.png "ADC Diagram")


# Tutorial

For this explanation, we will consider a 16-bit ADC, such as the Adafruit ADS1115, which is used in the [Train Detection project](Train-Detection), and its use to read analog voltages coming out of a MaxBotix MB7363 ultrasonic sensor, used in the [Distance Sensors](Distance-Sensors) page. We will also use a Raspberry Pi, which doesn't have a built in ADC. We will also assume that you have already installed the ADS1115 drivers. If you don't know how to do that, find it [here](Train-Detection).

The MB7363 operates on 5V, and can detect objects of up to 10,000mm (10m) away. It outputs a value from 0V to its input voltage (5V) proportional to the distance it senses.

![alt text](images/general_design/distance_sensors/ultrasonic.JPG "MB7363")

Basically, an ADC will convert an analog voltage input to a numerical (16-bit number, this case) output. The range of that number will go from 0 to 2^(number of bits) or 2^(number of bits-1) if it's going to be used in signed mode. The ADS1115 will be used in signed mode, so its output counts range from 0 to 2^15 => 0 to 32768.

These counts are directly proportional to the max input voltage that the ADS is expecting. For example, if the max input voltage is 4.096V, then a reading of 32768 on the I2C bus means 4.096V is being read on the ADC, and 32768/4.096 = 8 counts will be outputted for each 1mV, or 1 count per 0.125mV.

You can set the max voltage to expect by changing the gain value in the Raspberry Pi python code that imports the ADS1115 library. A basic example can be seen [here](https://github.com/adafruit/Adafruit_Python_ADS1x15/blob/master/examples/simpletest.py) and full use is also seen in the [control script](https://github.gatech.edu/llerner3/vip/blob/VIP_Spring2017/TrainDetecton/TrainSensors.py) for the Train Detection under the ultrasonic thread. In the case of Arduinos (built in ADCs), they expect 5V with a gain of 1, and you can change the gain internally.

![alt text](images/general_design/adc_tutorial/ads1115.jpg "ADC Diagram")

In our case, we will use a gain parameter of 2/3, which corresponds to a max input voltage of 6.144V. A gain parameter of 1 will not be enough, since the max voltage for that is 4.096, and the max output voltage of the ultrasonic sensor is going to be very close to its supply voltage (5V) to correspond to a distance of 10,000mm.

Now, the math is simple. Since we are ever only going to get 5V instead of 6.144V from the ultrasonic, the max count we can expect from the ADS1115 is (5/6.144) * 32768 = 26667 counts. And since 5V = 26667 counts = 10,000mm =>
the conversion factor from counts to mm is 26667/10000 = 2.6667. So now all we have  to do is divide the counts we read on the Pi and divide by 2.6667, and we will get the millimeter reading of the ultrasonic sensor!

The MB7363 sensor datasheet used this same logic for a 10-bit unsigned ADC, so their conversion factor is (2^10)/10000 = divide by 0.1024, or multiply by about 10, which is what they write.  The code to implement all this is linked in the repo under train detection.
