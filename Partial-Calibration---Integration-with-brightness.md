### Partial Calibration



**Problems with previous calibration method**

* Calibration of the surrounding environment took a very long time to finish (hours)
* If power goes out, or console resets, the calibration would start over from the beginning
* It used one calibration data, no matter the time of day, weather, or brightness of the area
***
**Partial calibration procedure:**

1. If previous partial calibration data exists, load the one with most data points.
2. Continue calibration and save the data in short time intervals.
3. If calibration data reaches sufficient number of data points, stop calibration.

This fixed the issue of having one giant calibration data that would fail to save if interrupted in its hours-long data gathering.
***
**Integration with brightness values**

Since the images taken from the the camera can vary with multiple of variables such as seasons and weather, categorization of calibration data for such variables seemed necessary.

We chose to categorize the calibration data with brightness, as it would be relatively simple to implement, and would not require additional equipment or sensor readings. 

**Procedure:**
1. Read the average HSV data from the frame at given time interval and ± few frames.
2. Find the average value of V(which also stands for value) for these frames.
3. Determine the level of brightness given the value of V above.
Below is an example that shows the difference between the brightness levels:

![](https://github.gatech.edu/storage/user/3541/files/a1a93ece-25df-11e7-97e9-dad1bb323384)

4. When saving calibration data, append brightness level to the file name.

For example, data would be saved in the format: partial_12_320_1, and such would suggest a data for 12:00-1:00 with 320 data points at brightness level 1. 

The next time when the hour is 12, and the brightness also happens to be 1, it would load that calibration data and start recording on top of it. 


***

**Problems**

With there only being 5 levels of brightness, the difference between each levels of brightness is quite big; however, adding more levels of brightness would mean more categorization and division of calibration data, and thus would increase the total time required for complete calibration.
 