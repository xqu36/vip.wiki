#Overview#
The aux box is an acrylic box that mounts onto the side of the master box. It provides temperature, pressure, carbon monoxide, visible light, inferred and ultraviolet readings.

#Electronics#

The box consists of six sensors on three chips. These include Adafruit's SI1145 Breakout Board (ultraviolet, visible light, and inferred), Adafruit's BMP180 Breakout Board (pressure and temperature) and the MQ-7 Gas Sensor Module (carbon monoxide). The SI1145 and BMP180 are both on the same i2c bus and take 3.3v. The MQ-7, however, requires 5v and is analog. In the box with these sensors are three LEDs. Two white LEDs on a separate power line to be used as indicators for the master box and the third (green) to indicate that the box is receiving power. The aux box connects to the master box with an RJ-45 cable. A schematic is below:

![](https://github.gatech.edu/storage/user/8162/files/a30d4f88-4a77-11e6-818e-c2236e71afdc)

The RJ-45 connects to the Zedboard via PMOD JA1 and ADS1115 (ADC). Because the MQ-7 outputs an analog signal, it must be converted to i2c to be read by the Zedboard. The following is a schematic for the opposite side of the RJ-45 shown previously:

![](https://github.gatech.edu/storage/user/8162/files/e4552f84-4a7b-11e6-9115-cbb172c5e6fa)