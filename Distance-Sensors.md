This page will detail implementation of two distance sensors - the MaxBotix MB7363 ultrasonic sensor and the Garmin LIDARLite v3 sensor. The ultrasonic sensor can detect objects up to 10,000mm away, while the LIDAR can detect objects up to 40cm away.

# ToC

1. [Setup](#setup)

2. [Ultrasonic](#ultrasonic)

3. [LIDAR](#lidar)

4. [Exponential Moving Average](#exponential-moving-average)

5. [Testing](#testing)
    1.  [Phase 1](#phase-1)
    2.  [Phase 2](#phase-2)
    3.  [Analysis](#analysis)

6. [Relevant Issues](#relevant-issues)

# Setup

![alt text](images/general_design/distance_sensors/us_lidar_ckt.jpg "US and LIDAR setup")

The experimental setup is shown in the circuit diagram above.  Each item in the setup (including the Arduino and the Pi)  is  powered from 5V that is stepped down from a 12V power supply (except the ADS1115, which is powered from the 3.3V pin from the Pi). The    ultrasonic    sensor    outputs    an    analog    voltage corresponding  to  the  distance  it  reads,  which  goes  into the  ADS1115  analog  to  digital  converter,  which  is  then connected to the Raspberry Pi through I2C protocol. The LIDAR  sensor  is  connected  first  to  an  Arduino  Nano through  I2C,  then  the  Nano   is   connected  to  the   Pi through  USB  cable  and  transmits  data  to  it  through serial.

# Ultrasonic

At the basic level, the ultrasonic sensor detects objects by sending a sound wave out and waiting for it to be reflected back to the unit. The ultrasonic sensor used in this study is the MaxBotix MB7363 HRXL-MaxSonar-WRLS Outdoor sensor found [here](http://www.maxbotix.com/Ultrasonic_Sensors/MB7363.htm). It can detect objects up to a maximum range of 10m (10,000mm), and has an analog output on pin 3 which outputs a voltage from 0 to Vdd, which in our case is 5V. To use it, you need to follow these steps:

1. Wire it to your system (in our case, Pi with ADS1115 ADC)
  - Subtask: install ADS1115 driver on Pi, not necessary if ADC is built in, like Arduino's ADC
2. Write python code to get its value

![alt text](images/general_design/distance_sensors/ultrasonic.JPG "MB7363")

Wiring it is just connecting pin 6 to the Vdd (5V) rail and pin 7 to the GND rail. Then connect pin 3 to your analog to digital converter module. You need to do this because Raspberry Pis don't have an analog input (ADC) built in. In this implementation, an [Adafruit ADS1115](https://www.adafruit.com/product/1085) 16-bit ADC is used. Before being able to interpret the ADCs readings, you need to know how an ADC works.

## ADC Usage
If you don't know how to set up the ADC (ADS1115) with the Pi, which basically means installing drivers and connecting it to the I2C bus, it is detailed in [Train Detection](Train-Detection).

Then go to the [ADC Tutorial](ADC-Tutorial) to learn how to use it to interpret values from the ultrasonic sensor. In short form, if you run this code in Python on the Pi

```python
adc = Adafruit_ADS1x15.ADS1115()
reading = adc.read_adc(adc_channel, gain=2/3)/conversion_factor
```
Where adc_channel is 0-3 as seen in the circuit diagram, and conversion factor is 2.6667, as derived in the tutorial, you can get the ultrasonic reading in millimeters.

The ultrasonic sensor also outputs its reading through serial protocol on a different pin, but this pin is not used because the RX/TX pins are used to gain access into the Raspberry Pi with a computer when no network is available. More information on how to do this is below.

# LIDAR Sensor

The LIDAR (Light Imaging, Detecting, And Ranging) works in a similar manner to the ultrasonic sensor, except instead of emitting a sound wave, it emits a concentrated beam of light. It finds the distance by measuring how long it takes for the light to be reflected, using the known speed of light.

![alt text](images/general_design/distance_sensors/lidar.JPG "LIDAR")

The LIDAR module used in this study is the [Garmin LIDAR-Lite v3](https://www.google.com/webhp?sourceid=chrome-instant&ion=1&espv=2&ie=UTF-8#q=garmin+lidar+lite+v3). It can detect objects up to a maximum range of 40m (4,000cm) and simply outputs its reading in centimeters through the I2C protocol. The Raspberry Pi did not have an open source library to interface with the LIDAR but the Arduino did. Therefore, the Arduino Nano handles the LIDAR readings, calculates the exponential moving average (see section 3A), and sends it to the Raspberry Pi using serial protocol over a mini-USB to USB Type A cable. The default data transfer rate of the LIDAR is 100kbits/sec, and the baud rate of the serial USB connection is 115200 bits/sec, which assures that data will be transferred on time to the Raspberry Pi.

Data can be transferred by doing this on the Arduino side
```
Serial.begin(115200)
Serial.println(lidar_reading)
```

and this on the Pi side
```python
import serial
ser = serial.Serial("/dev/ttyUSB0", 115200)
lidar_value = ser.readline().strip() # strip any trailing newline characters
```

The way to use the LIDAR is to connect its red wire to 5V, the black wire to GND, the green wire to A5 on the Arduino Nano (SCL) and the blue wire to A4 on the Arduino (SDA). Then simply download [this](https://github.com/garmin/LIDARLite_v3_Arduino_Library) library and follow [this](https://github.com/garmin/LIDARLite_v3_Arduino_Library/bob/master/examples/GetDistanceI2c/GetDistanceI2c.ino) example to get readings from the LIDAR. Before sending it to the Pi with the code above, we will have to do one more thing...

# Exponential Moving Average (EMA)

The exponential moving average is a of moving average, very similar to a simple moving average, which is usually the first moving average that most think to implement. The difference is that each value is weighted equally in a  simple moving average, whereas in an EMA more recent values are given a higher weight in the exponential moving average.  

The way to implement a simple moving average of length N is to collect N samples, find the mean of the samples (sum the samples and divide by N), and when a new sample is collected, replace the oldest sample with the new one. The mean is then calculated again, and this cycle continues, with each value having a constant weight of 1/N when it is in the window, and 0 when it is not. In C, which is what the Arduino Nano is programmed in, requires a buffer to remember past values and drop the oldest one as newer ones come in. This is memory intensive and time consuming. Furthermore, an equal weighting of 1/N is not ideal because when looking for a train, more recent values should be emphasized to trigger a faster detection.  On the other hand,  the below graph shows the weighting scheme of an exponential moving average. Notice how the weighting of older samples decays exponentially.

![alt text](images/general_design/distance_sensors/ema_weights.jpg "EMA weights")

The exponential moving average can be easily calculated with only the current moving average and the most recent input with

EMA = α * input + (1-α) * EMA                                  

Where

α = 2/(N+1)

and where N is the desired window length. Note that no buffer is needed, which makes programming the solution extremely simple. In this experiment, N(ultrasonic) is set to 4, and  N(LIDAR)  is  set  to  100.  This  is  because  the  ultrasonic sensor samples at a much slower rate than the LIDAR.

# Testing

Testing of this setup involved 2 experimental phases. The first preliminary phase involved a simple setup in which the two sensors were pointed against a wall inside a room with nothing blocking the path. The second was actual train testing at the North Avenue Station.

## Phase 1

For phase one, the ultrasonic and LIDAR sensors were then tested at 1, 2, 3, and 4 meter distances from the wall. The percent errors are shown here:

![alt text](images/general_design/distance_sensors/phase1_error.jpg "First Stage Error")

The LIDAR percent error is unacceptable at the beginning, but quickly decreases. That is because it stays at around 30cm off target for each distance. The ultrasonic stays below ten percent the whole time, which is not too bad.


## Phase 2

The second phase of the study involves real time MARTA train detection. For this, the sensor setup was taken to the North Avenue MARTA station, and situated on the far end of the platform so that the sensors could be exposed to the full duration of train arrival. The distance between the sensor box and the edge of the platform (where the train will be) was measured to be 81 in, or approximately 205.7 cm. The control script was started a shortly before the train was visible, and was stopped shortly after the train stopped and went out of the sensors’ ranges. A photo of the setup and results are shown below.

![alt text](images/general_design/distance_sensors/marta_setup.jpg "MARTA Setup")


![alt text](images/general_design/distance_sensors/train1.jpg "Train 1 Results")


![alt text](images/general_design/distance_sensors/train2.jpg "Train 2 Results")


![alt text](images/general_design/distance_sensors/train3.jpg "Train 3 Results")

Each trial consists about 125 data points, where each point is the exponential moving average of the sensor at that time. Before the train arrives, each sensor emits a stable moving average at around 1200 cm (12 m) for the LIDAR and 600 cm (6 m) for the ultrasonic. Once the train arrives, the moving average of both sensors drops extremely quickly to reflect the distance between the sensor and the train, and stays stable for the duration of the train’s passing. When the train passes, the moving average returns to its initial state.

## Analysis

During preliminary testing, the errors that appeared seemed somewhat concerning. Although the actual value could be calibrated for using a predicted error, there was no apparent reason as to why the sensors were off by so
much in the first place. Surprisingly, though, the sensors passed with flying colors when put to the test at the MARTA station. The plots of the three trials look very similar, which provides strong evidence for the precision of the system. The percent errors for the MARTA trials are also much less than from preliminary testing, and in the ultrasonic sensor’s case, below two percent for all three trials!

The reason for these discrepancies is likely due to the temperature conditions for the ultrasonic and the reflectivity level of the surface for the LIDAR. The temperature in the North Avenue MARTA station, which is underground, is significantly lower than the temperature of the above ground, indoor location. Furthermore, the reflectivity of the MARTA train, built of metal, is different than the drywall used for preliminary testing. Before using these sensors on the actual trains in Decatur, it will be wise to run trials and see what kind of calibration will be needed, especially because temperature fluctuates wildly outside near the CSX trains.

Even with these errors, though, the beauty of both sensors and the exponential moving average is that thereis almost no sporadic noise and a consistent, binary system is achieved. There is a significant distinction between when a train is present and when it is not, and there is very little delay between a train arriving or a train leaving and the moving average to change accordingly (< 2 seconds in most cases). This distinction allows for a detection margin to be built in the future node that is wide enough to allow for some error, but not enough so that false detections can occur.


# Relevant Issues

## [Issue 226: Train Detection](https://github.gatech.edu/llerner3/vip/issues/226)

## [Issue 171: New Sensor Integration](https://github.gatech.edu/llerner3/vip/issues/171)
