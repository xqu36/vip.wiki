# I2C Devices and Accelerometer Data

## Overview

This semester, I began to tackle the issue of using vibration sensors for train detection. Initially I looked into using a purpose built vibration detector, however after some research and talking to previous members of the project, I came to the conclusion that an actual vibration sensor may not be the best approach. Ultimately, I started using an accelerometer to detect the board's motion. Using an accelerometer ultimately involved porting Adafruit Arduino drivers to work on the PYNQ board, and modifying PYNQ's native I2C driver to allow for improved functionality for interfacing with common I2C devices.

## Deciding on a Sensor

While initially it seemed like a vibration sensor was desired, it became apparent that these sensors were either prohibitively expensive and rich with features we didn't need, or incredibly cheap and would have required considerable effort to sample data from. I ended up using an [accelerometer](https://www.adafruit.com/product/2019) that we had on hand.

## Porting the Drivers

For the most part, porting over the drivers for the accelerometer (and eventually an IR sensor for testing the use of multiple I2C devices) proved mostly painless, as I was able to find a [python driver](https://github.com/adafruit/Adafruit_CircuitPython_MMA8451) for the accelerometer and a [C driver](https://github.com/adafruit/Adafruit_SI1145_Library) for the IR sensor. Both were written for use with an Arduino, using its built in I2C support.

## Modifying the PMod IIC Interface

I ran into problems when trying to use these drivers with the provided I2C driver on the PYNQ board. I ended up having to modify the existing PMod_IIC send function to allow for more fine-grain control over data transmission across the I2C channel. By allowing for an optional stop bit, I was able properly interface with these devices, according to the I2C timing diagrams outlined in their datasheets:

![I2C timing diagram for the MMA8451 Accelerometer](images/i2c_diagram.png)

This is the modified `send()` function:
    
    def send(self, iic_bytes, stop=True):
        """This method sends the command or data to the driver.

        Parameters
        ----------
        iic_bytes : list
            A list of 8-bit bytes to be sent to the driver.

        Returns
        -------
        None

        Raises
        ------
        RuntimeError
            Timeout when waiting for the FIFO to be empty.

        """
        # Enable IIC Core
        self._iic_enable()

        # Transmit 7-bit address and Write bit (with START)
        self.iop.write_cmd(self.dtr_addr, 0x100 | (self.iic_addr << 1))

        # Iteratively write into Tx FIFO, wait for it to be empty
        for tx_cnt in range(len(iic_bytes)):
            timeout = 100

            # Construct the TX word
            if ((tx_cnt == len(iic_bytes) - 1) and stop):
                tx_word = (0x200 | iic_bytes[tx_cnt])
            else:
                tx_word = iic_bytes[tx_cnt]

            # Write data                                                        
            self.iop.write_cmd(self.dtr_addr, tx_word)
            while ((timeout > 0) and \
                        ((self.iop.read_cmd(self.sr_addr) & 0x80) == 0x00)):
                timeout -= 1
            if (timeout == 0):
                raise RuntimeError("Timeout when writing IIC.")

        sleep(I2C_DELAY)

For a more in depth tutorial on porting drivers to the PYNQ and on using the updated pmod_iic.py, check out [Porting I2C Sensor Device Drivers to the PYNQ](porting_i2c_drivers)

## Using the Drivers

### Setting up the Devices

First, the devices need to be connected to the board. This may vary based on the implementation of the drivers being used, but for both the MMA8451 (accelerometer) and the SI1145 (IR sensor), the pin usage is the same:

Power and ground as normal, pin 3 to SCL (serial clock), and pin 2 to SDA (serial data)

![](images/pmod_pinout.png)

Thanks to I2C every sensor can share these 4 pins, so wiring up multiple devices is simple, and efficient.

Here's an image of a board with multiple sensors connected:

![](images/board_w_acc.jpeg)

Now that the devices are connected to the board and wired up properly, interfacing with them from the PYNQ is pretty simple.
Just import the python driver into your program, initialize it, and it is ready to go. If there is an error in the wiring, the driver will send out an alert.

Here's an example program using the MMA8451:

    import adafruit_mma8451 as m                                                    
    from pynq.board import Switch                                                    
    from pynq.board import Button                                                   
    from pynq.board import LED                                                      
    from pynq.board import RGBLED                                                   
    from time import sleep                                                          
                                                                                
    sw = Switch(0)                                                                  
    bt = Button(0)                                                                  
    led = LED(0)                                                                    
    rgb = RGBLED(4)                                                                 
                                                                                
    acc = m.MMA8451() # this is where we initialize the device, and where any errors are thrown if wiring is wrong                                                                 
    while(True):                                                                    
      sleep(0.1)                                                                    
      rgb.write(acc.orientation)                                                    
    if(sw.read()):                                                                
      led.on()                                                                    
      print(acc.acceleration)                                                     
    else:                                                                         
      led.off()                                                                   
    if(bt.read()):                                                                
      led.off()                                                                   
      rgb.off()                                                                   
      break    

Using the SI1145 works in much the same way.
You can see the code for all the drivers here:
 * [MMA8451](https://github.gatech.edu/llerner3/vip/tree/master/smart_cities/generalInfrastructure/pnyq_drivers/adafruit_mma8451.py)
 * [SI1145](https://github.gatech.edu/llerner3/vip/tree/master/smart_cities/generalInfrastructure/pnyq_drivers/adafruit_si1145.py)
 * [pmod_iic](https://github.gatech.edu/llerner3/vip/tree/master/smart_cities/generalInfrastructure/pnyq_drivers/pmod_iic.py)

## Future Work

There are certainly several things left to be done in order to have proper train detection. This is really just the ground work for setting up a fully-featured sensor array on the PYNQ.

Things to add in the coming semesters should include:
 * Integrating new sensors into the box
 * Proper data analysis with the sensor data
 * Data transmission across the web, back to a server, possibly for analysis in a centralized location, rather than on each device, depending on the resources required for the task
 * A proper board to hold the I2C sensors (especially with acceleration data, something more stable than a breadboard would be nice)


