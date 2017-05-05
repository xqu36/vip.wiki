This wiki is about calibrating a NO2 air quality box. For other details about the NO2 box see the following wiki pages:

[wiki detailing research put into parts selection](https://github.gatech.edu/llerner3/vip/wiki/Air-Quality-Box-Research)

[wiki detailing AlphaSense sensors](https://github.gatech.edu/llerner3/vip/wiki/Measuring-Air-Quality-with-the-Alphasense-Sensors)

[wiki detailing sensor construction](https://github.gatech.edu/llerner3/vip/wiki/Air-Quality-Box-Construction)

The rig to test the sensor supplies the sensor with NO2 and Nitrogen. It is composed of a nitrogen tank, an NO2/Nitrogen tank of some specified concentration, and instrument or controlling flow rate and dry cals for measuring flow rate. A mock up drawing of the set up is below:

![](Air_Quality_Sensor_Suite/Enclosure/calibrate.JPG)

Keep in mind that the total flow rate must be greater than the flow rate of the air quality box (~.5 L/min).

Steps to calibrate:

1. Set up the rig and choose a starting flow rate for the nitrogen tank. You should be able to reach other concentrations desired starting at this point. It is helpful to work from an already created calibration excel sheet this can be found in the calibration folder of the Air Quality folder.

2. For more stable readings, let the rig run for 6 hours with clean nitrogen. This will be your new zero offset.

3. Change the flow rate for the NO2/Nitrogen tank to match desired NO2 concentration. A formula for finding NO2 flow rates based off desired concentration, NO2 concentration in the tank and the flow rate of the Nitrogen tank is given below.

![](Air_Quality_Sensor_Suite/Enclosure/notes.JPG)
