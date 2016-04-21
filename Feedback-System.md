The current feedback system implemented for the box consists of EL Wire controlled by a GPIO pin on the ZedBoard. The full implementation uses an inverter and a relay in order to power the EL Wire correctly and control it.

##Adding GPIO in Project##
In order to be able to control the EL Wire, an external GPIO pin output had to be added to the baseline Vivado project.

##EL Wire##
![EL Wire](https://cdn.sparkfun.com//assets/parts/4/5/1/3/10195-00.jpg)

The [EL Wire](https://www.sparkfun.com/products/10195) used for this project was from Sparkfun and 3 meters long. It needs an AC current to be powered so an inverter needs to be used. The [inverter](https://www.adafruit.com/products/448) used for this project takes in a 12V input and generates the AC current needed. 

##Relay Circuit##
![Beefcake Relay](https://cdn.sparkfun.com//assets/parts/6/3/9/0/11042-02.jpg)

A power relay was used for this implementation because the Zedboard does not have enough Voltage to power the EL Wire. The Zedboard has a max 3.3V output and that is not nearly enough. With the power relay, a low voltage signal, such as the output from our Zedboard, is able to act as a control signal to a switch. This allows a higher power source to be inputted to our inverter and controlled.

The power relay connects the power supply and the 12V inverter for our EL Wire. When ever the control signal turns high from our Zedboard, the NPN transistor in the relay connects to ground, allowing current to flow to the inverter.

##Controlling Feedback System##

Controlling the feedback system is relatively simple. All that needs to happen i to turn the GPIO output on or off. This can be done by poke commands. The poke command is simple and only has two arguments, the address where you are poking and the value you want to give it. For example:

```
poke 0x41220000 0x0000
```

This poke's the address 0x41220000 with the value 0x0000.

##Future Updates## 
Multiple different types of LEDs were considered to be used, but EL Wire was chosen for it's simplicity. There are also 