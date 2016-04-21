The current feedback system implemented for the box consists of EL Wire controlled by a GPIO pin on the ZedBoard. The full implementation uses an inverter and a relay in order to power the EL Wire correctly and control it.

##Adding GPIO in Project##
In order to be able to control the EL Wire, an external GPIO pin output had to be added to the baseline Vivado project. First, an external interface had to be made. Also, a new AXI_GPIO block has to be made for this interface to connect to. Then the wrapper file had to be edited to include the new output. After that, the project needs to be synthesized and pins need to be assigned to the project

![](https://github.gatech.edu/storage/user/3414/files/a54e2e2a-00c6-11e6-9a7e-ff7e2bfcb583)

In this project, the new GPIO was assigned to pints AA9 and Y10. These correspond to Pmod connections on the board which is where the wires will be running from.

##EL Wire##
![EL Wire](https://cdn.sparkfun.com//assets/parts/4/5/1/3/10195-00.jpg)

The [EL Wire](https://www.sparkfun.com/products/10195) used for this project was from Sparkfun and 3 meters long. It needs an AC current to be powered so an inverter needs to be used. The [inverter](https://www.adafruit.com/products/448) used for this project takes in a 12V input and generates the AC current needed. 

##Relay Circuit##
![Beefcake Relay](https://cdn.sparkfun.com//assets/parts/6/3/9/0/11042-02.jpg)

A power relay was used for this implementation because the Zedboard does not have enough Voltage to power the EL Wire. The Zedboard has a max 3.3V output and that is not nearly enough. With the power relay, a low voltage signal, such as the output from our Zedboard, is able to act as a control signal to a switch. This allows a higher power source to be inputted to our inverter and controlled.

The power relay connects the power supply and the 12V inverter for our EL Wire. When ever the control signal turns high from our Zedboard, the NPN transistor in the relay connects to ground, allowing current to flow to the inverter.

##Wiring##

To wire the

##Controlling Feedback System##

Controlling the feedback system is relatively simple. All that needs to happen i to turn the GPIO output on or off. This can be done by poke commands. The poke command is simple and only has two arguments, the address where you are poking and the value you want to give it. To find the address of the GPIO, you would have to go to the block design and then the address editor for the project. Since the GPIO is using axi_gpio2, the base address would be 0x4122_0000. This will be used for the peek and poke. Now with the address, peeking and poking is easy. Alos, be sure to get rid of the underscore in the address when using the address. For example:

```
poke <address> <value>

poke 0x41220000 0x0001
```

This poke's the address 0x41220000 with the value 0x0001.  This would output a 1 to ext_led[0]. If I wanted to output 1's to both ext_led[0] and ext_led[1], I would do:

#Application#
For use in other applications, a python script could be easily used. Using the [subprocess](https://docs.python.org/2/library/subprocess.html) module, 

##Future Updates##
Multiple different types of LEDs were considered to be used, but EL Wire was chosen for it's simplicity. There are also 