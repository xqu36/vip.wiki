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