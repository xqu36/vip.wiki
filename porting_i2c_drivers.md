# Porting I2C Sensor Device Drivers to the PYNQ

If you want to add a new I2C device to the sensor node, chances are you are going to have to port or create a driver for it that will work on the PYNQ board. Hopefully this guide is helpful in getting you started.

### Software Prereqs

The only additional software you'll need to follow this guide on the PYNQ is a modified version of the `pmod_iic.py` library found in `pynq/iop` on the board. These modifications were made to allow most devices to properly interface with the PYNQ's I2C IO processor. The factory version does not have the flexibility/functionality required to communicate with the sensors currently used with the board.

The modified version can be found here: [pmod_iic.py](https://github.gatech.edu/llerner3/vip/tree/master/smart_cities/generalInfrastructure/pnyq_drivers/pmod_iic.py)

## Porting Existing Drivers to the PYNQ

Chances are, if you are using a relatively common part from Adafruit, Sparkfun, or similar, there already exist some form of open source drivers written in C (and occaisonally Python). If you find one of these, then porting them over to the PYNQ is pretty painless.

For the current devices on the board (the MMA8451, and the SI1145), Adafruit provided open source Arduino drivers (in C and Python for the MMA8451, and in C++ for the SI1145) with decent documentation. If this is the case for you, the task really just involves replacing the existing I2C device calls (for the SI1145 Arduino driver these looked like Wire.read() and Wire.write()) with the appropriate PMod_IIC calls (read() becomes receiv(), write becomes send(), etc.). Here's an example of porting the internal `_write_u8` function for the MMA8451:

Original:

    def _write_u8(self, address, val):
      # Write an 8-bit unsigned value to the specified 8-bit address.
      with self._device as i2c:
        self._BUFFER[0] = address & 0xFF
        self._BUFFER[1] = val & 0xFF
        i2c.write(self._BUFFER, end=2)

Ported for the PYNQ:

    def _write_u8(self, address, val):
      iic = self._device
      self._BUFFER[0] = address & 0xFF
      self._BUFFER[1] = val & 0xFF
      iic.send(self._BUFFER[:2])

## Writing New Drivers for the PYNQ Using Datasheets

This process is more difficult than the previous, and is likely a rare case. It requires reading the device's datasheet and paying close attention. But the basic workflow is something like this:

 * Create constants for any important device parameters, values, and registers that you're going to need to use.
 * Using the I2C timing diagram in the driver, write compliant functions for sending and receiving data from the device (this can be a little more complicated than just reading from a register, sometimes a control register must be written to first, or something else, but the process will be described in the datasheet)
 * Write a proper init function for the device that makes sure the correct device is at the I2C address you gave it (most I2C devices have a hard-coded device address, this is the one to check for)
 * Write any higher level function you would want to use to get useful data off of the device (i.e. taking sensor readings, changing device parameters, etc.)
     * Usually this is only 4 or 5 functions, the user doesn't necessarily require full interaction with every aspect of the device.
 * If you get stuck, looking at device drivers for similar devices is pretty helpful, there tends to not be too much variation between them all.