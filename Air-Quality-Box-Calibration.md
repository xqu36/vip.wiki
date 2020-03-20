This wiki is about calibrating a NO2 air quality box. For other details about the NO2 box see the following wiki pages:

> [Air Quality Box Construction](Air-Quality-Box-Construction)

> [Air Quality Box Measurements](Air-Quality-Box-Measurements) 

> [Air Quality Box Research](Air-Quality-Box-Research)

The rig to test the sensor supplies the sensor with NO2 and Nitrogen. It is composed of a nitrogen tank, an NO2/Nitrogen tank of some specified concentration, and instrument or controlling flow rate and dry cals for measuring flow rate. A mock up drawing of the set up is below:

![](Air_Quality_Sensor_Suite/Enclosure/calibrate.JPG)

Keep in mind that the total flow rate must be greater than the flow rate of the air quality box (~.5 L/min).

# Steps to calibrate:

1. Set up the rig and choose a starting flow rate for the nitrogen tank. You should be able to reach other concentrations desired starting at this point. It is helpful to work from an already created calibration excel sheet this can be found in the calibration folder of the Air Quality folder.

2. For more stable readings, let the rig run for 6 hours with clean nitrogen. This will be your new zero offset.

3. Change the flow rate for the NO2/Nitrogen tank to match desired NO2 concentration. A formula for finding NO2 flow rates based off desired concentration, NO2 concentration in the tank and the flow rate of the Nitrogen tank is given below. This formula can also be seen in any calibration excel sheet.

![](Air_Quality_Sensor_Suite/Enclosure/notes.JPG)

Here is the formula for determining the flow required to achieve a target NO2 concentration:
![](Air_Quality_Sensor_Suite/Enclosure/Eq1.gif)

For example, at the time of writing, we used an NO2 tank with a total concentration of 98500ppb. Arbitrarily choosing a value the flow of the N2 tank and with a 200ppb NO2 value in mind, the above equation produces the desired NO2 flow rate:

![](Air_Quality_Sensor_Suite/Enclosure/Eq2.gif)

4. Create an equation for turning raw ADC values into voltages. As of now this is done by multiplying each reading by (.512 / 32767). It depends on the gain setting of the ADC look at the first couple of lines in the code and it will be clear how to turn readings into voltages.

5. Create a running average of ~3min of each reading to help smoothen out the graph. This is an example of a zero measurement, two concentrations, another zero reading then a bunch of different concentrations:

![](Air_Quality_Sensor_Suite/Enclosure/example.png)

6. Determine where it would be best to measure average voltage output for each desired concentration. This is done by looking where the graph smoothens out after first coming into contact with the new concentration.

7. Subtract the average zero working electrode voltage from each average WE concentration and subtract the average zero AUX voltage from each average AUX concentration.

8. Subtract the Aux voltage from the Working Electrode reading.

9. Plot concentration v. Average reading. An example of this can be found below:

![](Air_Quality_Sensor_Suite/Enclosure/graph.png)

10. When concentration is zero there should be a zero reading but this can be fixed by making the linear line of best fit intercept y=0 at x=0. Use the equation for the line of best fit to transform voltage into concentration.

# Updates

The following graphs contain new calibration curves for NO2 and OX, respectively, for node box 2. They include values up to 1ppm for each. 

![NO2 Calibration Curve](images/general_design/AirQuality/New_NO2_Calibration_Curve.png)
![OX Calibration Curve](images/general_design/AirQuality/New_OX_Calibration_Curve.png)

### Improvements:

A simple moving average (SMA) was added to help smooth out the data. Since the Alphasense sensors have a +/-15ppb accuracy, using an SMA shows more clearly the sensors' response. Below is an example of setting the window size of the SMA from 10 to 50 data points. The blue graph line shows the NO2_ppb values being outputted from the Arduino. The red graph line shows the SMA. The more data points, the more the history to base the SMA on and the smoother the data. NOTE: due to the limited amount of flash memory of the Arduino Nano the window size cannot be very large.

![NO2 SMA](images/general_design/AirQuality/sma_n=10.png) 
![NO2 SMA](images/general_design/AirQuality/sma_n=50.png) 

There needs to be some testing to see what happens when we change the temperature of the box. From the data sheet it appears that this is taken into account by transforming the slope (sensitivity) but more research testing should be done.