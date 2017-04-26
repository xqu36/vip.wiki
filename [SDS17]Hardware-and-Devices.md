### Devices Used in Prototype Design

##### SD Card and File Structure

> [Uses the SD Arduino Library](https://www.arduino.cc/en/reference/SD)

> [Diagrams based on MicroSD Transflash BO](https://www.sparkfun.com/products/544)

The current data collection state acquires data from the integrated sensors and saves the data into a CSV format text file on the Mico SD card. Using the micro SD card meets the 2 week collection period, as well as allows for future design based on larger collection periods, or for network/reader down periods in which the data can't be collected for an extensive set of time.