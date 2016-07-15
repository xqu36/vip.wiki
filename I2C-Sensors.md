#Overview#
The aux box is an acrylic box that mounts onto the side of the master box. It provides temperature, pressure, carbon monoxide, visible light, inferred and ultraviolet readings.

#Electronics#

The box consists of six sensors on three chips. These include Adafruit's SI1145 Breakout Board (ultraviolet, visible light, and inferred), Adafruit's BMP180 Breakout Board (pressure and temperature) and the MQ-7 Gas Sensor Module (carbon monoxide). The SI1145 and BMP180 are both on the same i2c bus and take 3.3v. The MQ-7, however, requires 5v and is analog. In the box with these sensors are three LEDs. Two white LEDs on a separate power line to be used as indicators for the master box and the third (green) to indicate that the box is receiving power. The aux box connects to the master box with an RJ-45 cable. A schematic is below:

![](https://github.gatech.edu/storage/user/8162/files/a30d4f88-4a77-11e6-818e-c2236e71afdc)

The RJ-45 connects to the Zedboard via PMOD JA1 and ADS1115 (ADC). Because the MQ-7 outputs an analog signal, it must be converted to i2c to be read by the Zedboard. The following is a schematic for the opposite side of the RJ-45 shown previously:

![](https://github.gatech.edu/storage/user/8162/files/e4552f84-4a7b-11e6-9115-cbb172c5e6fa)

#Enclosure Construction#

The box is encased in a 1/8” clear acrylic. It is designed to have two chambers. One of them will protect the electronics by being completely waterproof while the other will allow for air to waft in so the carbon monoxide sensor will be as accurate as possible. The acrylic parts are assembled and waterproofed with silicone. To make a box, open the .DXF file on inkscape, arrange the pieces how they will be cut and print using a laser cutter. To add an engraved logo, change the color of the cut parts to red and change the engraved part to solid black on inkscape and set your printing instructions accordingly. To assemble, use silicone on the inside to secure the parts together. When all of the parts have been glued, cover all of the faces with tape while excluding the edges and corners. Paint the bare acrylic with silicone then remove the tape for a smooth edges and clean faces. A picture of the inkscape project with the engraved GT logo is shown below:

![](https://github.gatech.edu/storage/user/8162/files/3474f890-4a7d-11e6-8554-15319a333cc1)

![](https://github.gatech.edu/storage/user/8162/files/828cbf08-4a7e-11e6-9cb9-aa6eb087b159)

#Zedboard Requirements#

To enable all of these sensors on the Zedboard, two packages were installed: 1)  install python-smbus, and 2) python-numpy. One library was also installed in the Adafruit_Python_BMP-master folder (cd into it and use “sudo python setup.py install”.) I2c bus 1 was also activated and connected to PMOD JA1 in the block diagram. This can be done using vivado.

#Useful Information#

The Data sheets/ websites for the sensors can be found at the following links:


Visible/ UV: SI1145:  https://learn.adafruit.com/

Pressure/ Temp: BMP180: https://www.adafruit.com/

CO sensor: MQ-7: http://www.gearbest.com/

Camera: ELP USB with Camera … 2.1mm: https://www.skodot.com/us/

Usb sound card: SYBA: http://www.newegg.com/Product/


##Useful commands:##

Find which register data is streaming from: sudo i2cdetect -y -r 1
