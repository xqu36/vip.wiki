# Introduction

This page reviews the Alphasense sensors and provides details on how they work and how they should be configured to use in the node boxes. At the time of writing, only the NO2 sensor has been explored in-depth. 

> [Air Quality Box Calibration](Air-Quality-Box-Calibration)

> [Air Quality Box Construction](Air-Quality-Box-Construction)

> [Air Quality Box Research](Air-Quality-Box-Research)

#  How Electrochemical Gas Sensors Work

## Background

The Alphasense toxic gas sensors are electrochemical sensors that operate in the amperometric mode. Electrochemical sensors consist of usually two or three electrodes within an electrolyte medium. An oxidation or reduction reaction occurs, dependent on the present gas, which generates an electric current proportional to the volume of the toxic gas. The Alphasense B4 toxic gas sensors we use include an additional 4th electrode to provide even better readings at lower concentrations (in the ppb range). Example toxic gases that can be measured with electrochemical gas sensors include NO2, CO, and SO2.

## Sensor Design

The Alphasense B4 sensors have four electrodes: a working electrode, a counter electrode, a reference electrode, and an auxiliary electrode. 

The working electrode (WE) is the surface where the electrochemical oxidation (CO, H2S, NO, SO2) or reduction (NO2, Cl2) occurs based on the present toxic gas. This electrode is exposed to the outside air and thus can be susceptible to poisoning gases (gases that either adsorb or react onto the catalyst which create unwanted by-product readings). 

The counter electrode (CE) balances the reaction of the working electrode. For example, if the WE oxidizes the gas, then the CE must reduce some other molecule to generate an equivalent current. 

- Working Electrode: CO + H2O —> CO2 + 2H+ + 2e- 
- Counter Electrode: ½O2 + 2H+ + 2e- —> H2O
- Overall Cell Reaction: CO + ½O2 —> CO2 

The reference electrode (RE) anchors the WE potential to ensure that it is always working in the correct region of a predetermined current-voltage curve which ensures that there is a constant sensitivity, good linearity, and minimum sensitivity to interfering gases. 

 ![Current-Voltage Curve](images/general_design/AirQuality/current_voltage_curve.png)

In the above figure, the plateau region shows that the generated current is almost independent of the supplied potential. This plateau occurs because the current is controlled completely by the diffusional flux or mass transport of the electroactive gas to the WE. On either side of the plateau region, the current is dependent on the electrochemical kinetics at the electrode/electrolyte interface which is exponentially dependent on the potential. The RE thus constraints the sensor to be operated in the plateau region so that the output current is not critically sensitive to the applied potential but rather to the oxidation/reduction that occurs at the WE. 

The fourth electrode, the auxiliary electrode (AE), is used to correct for zero currents. AE’s have a similar catalyst structure as the WE and so can measure any background current produced from solid electrode processes or from the electrochemistry involving the electrolyte. This AE current is subtracted from the WE current to give a corrected WE current that corresponds solely to the electrochemical reaction of the sampled gas. 

## The Zero Current

In addition to the WE current generated from the oxidation/reduction of the target gas, electrochemical amperometric gas sensors produce a background current called the zero current. Sources of this current can include anodization or cathodic reduction of the WE, electrochemical oxidation or reduction of the sensor electrolyte, or electrolyte contaminants by the WE and reduction of oxygen in the sampled air. Zero currents thus provide an incorrect WE current measurement and should be accounted for when calculating the gas concentration. They are measured using the AE that’s buried within the gas sensors and are subtracted from the raw WE output that’s read from the sensor. 

## Temperature Dependence

If you remember from chemistry class, the average kinetic energy of a molecule varies proportional to the ambient temperature. As such, the gas concentration will be affected by the sensitivity and zero current of the sensor according to the temperature. 

Note: While it is important to correct the data for temperature dependence, it is unnecessary to calibrate each individual sensor to find its percent dependence. Alphasense has ensured that a typical batch of sensors respond within a 95% confidence interval range and so a worst case error between the sensors is (+/-) 0.1 %/K. 

## Humidity Transients

Humidity changes in the environment can cause current spikes in the readings from the sensor. As the humidity decreases, there will first be a positive spike and then a negative spike. With a humidity increase, there will be a negative spike followed by a positive spike. These current spikes decay in about 10 minutes. 

Below is an example graph showing the current spikes as the humidity changes across an NO2 sensor.

![Humidity Transients](images/general_design/AirQuality/NO2_Humidity_Response.png)

# Calculating Gas Concentration

The sensors have been purchased with an ISB (Individual Sensor Board), a support circuit board that converts the current output of the sensor to a voltage reading with noise reduction for better resolution at low ppb levels. They require a 3.5 - 6.4 VDC input and consume less than 1.5mA. These boards are preconfigured for the type of sensor and are provided with the following parameters:

- WE electronic offset (mV)
- AE electronic offset (mV)
- Total WE zero offset (mV)
- Total AE zero offset (mV)
- WE sensitivity (mV/ppb)

The Total WE/AE zero offset are the electronic offsets plus the sensor zeros (sensor outputs in clean air) of each. 

To acquire the gas concentration, we will use the following equations:

1. WEu = WE_raw_output - WE_electronic_offset
2. AEu = AE_raw_output - AE_electronic_offset
3. WEc = WEu - n*AEu
4. gas_concentration = WEc / WE_sensitivity

where n is a coefficient factor of temperature dependence (refer to the table below provided by Alphasense).

| Temperature (ºC) | -30 | -20 | -10 | 0   | 10  | 20  | 30  | 40  | 50   |
|   -----------    | --- | --- | --- | --- | --- | --- | --- | --- | ---- |
| n_NO2            | 1.3 | 1.3 | 1.3 | 1.3 | 1.0 | 0.6 | 0.4 | 0.2 | -1.5 |
| n_CO             | 0.7 | 0.7 | 0.7 | 0.7 | 1.0 | 3.0 | 3.5 | 4.0 | 4.5 |

Taking the above values, a linear trendline can be found to estimate the coefficient factor. Below is an example of the linear trendline for the NO2 coefficient factor.

![NO2 Temperature Dependence](images/general_design/AirQuality/Temp_Dependence.png)

Each ISB provides three sets of wires (for a total of 6 connections):
- OP1 corresponds to the WE output of the sensor (green is ground)
- OP2 corresponds to the AE output of the sensor (green is ground)
- VDD (red) and GND (black)

To calculate the gas concentration:
1. Measure the WE and AE voltages from the OP1 and OP2 outputs. These will be the WE_raw_output and AE_raw_output respectively.
2. Subtract the WE electronic offset from the raw WE output. Similarly, subtract the AE electronic offset from the raw AE output. 
3. Determine the coefficient n using the table from above.
4. Use equation (3.) to get the corrected WE output.
5. Divide the WE corrected output by the sensitivity to acquire the gas concentration.

## Correcting for Data Skews for the NO2 sensor

The typical output voltage values for different concentration values of the Alphasense NO2 sensor can be viewed in the figure below. 

![NO2 Response](images/general_design/AirQuality/NO2_Response.png)

When no gas is applied to the sensor, there is an output voltage in the ~200mV range. This non-zero voltage is due to the electronic offsets of the ISB and is done so that the AE can be read as a positive value. Equations 1. and 2. show how the electronic offsets are subtracted from the output readings so that the result is based on the oxidation/reduction processes on the sensor. 

If the results differ from the expected value, several factors may be skewing the data:
- thermal transients can destabilize temporarily the sensor signal.
- humidity changes can also be destabilizing the sensor signal.
- diurnal and seasonal temperature/humidity patterns can shift calibration. 

As stated previously, the sensor's zero current is temperature dependent. This is already accounted for in Equation 3. with the n coefficient. But the sensor's sensitivity is also affected, and its relationship with temperature can be viewed in the figure below.

![NO2 Sensitivity Temp Dependence](images/general_design/AirQuality/NO2_Sensitivity_Temp_Dependence.png)

The graph shows how the sensitivity tends to increase as the temperature increases, and vice-versa. Thus Equation 4. becomes:

4b. gas_concentration = WEc / (WE_sensitivity*output_percent_correction)

For instance, if the ambient temperature is 30ºC, the sensitivity would be multiplied by roughly 1.05 to get a new sensitivity value.


# References

For further information regarding Alphasense sensors, check out their Application Notes:

- [Design Considerations in Gas Detector Sampling](http://www.alphasense.com/WEB1213/wp-content/uploads/2013/07/AAN_010.pdf)
- [How Electrochemical Gas Sensors Work](http://www.alphasense.com/WEB1213/wp-content/uploads/2013/07/AAN_104.pdf)
- [Environmental Changes: Temperature, Pressure, Humidity](http://www.alphasense.com/WEB1213/wp-content/uploads/2013/07/AAN_110.pdf)
- [Correcting for Background Currents](Air_Quality_Sensor_Suite/ISB/zero_current2.pdf)
- [ISB User Manual](Air_Quality_Sensor_Suite/ISB/ISB_User_Manual.pdf)