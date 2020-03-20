The current feedback system implemented for the box consists of EL Wire controlled by a GPIO pin on the ZedBoard. The full implementation uses an inverter and a relay in order to power the EL Wire correctly and control it.

## Adding GPIO in Project ##
In order to be able to control the EL Wire, an external GPIO pin output had to be added to the baseline Vivado project. First, an external interface had to be made. Also, a new AXI_GPIO block has to be made for this interface to connect to. Then the wrapper file had to be edited to include the new output. After that, the project needs to be synthesized and pins need to be assigned to the project

![](https://github.gatech.edu/storage/user/3414/files/a54e2e2a-00c6-11e6-9a7e-ff7e2bfcb583)

In this project, the new GPIO was assigned to pins AA9 and Y10. These correspond to Pmod connections on the board which is where the wires will be running from.

![New Block Diagram](https://github.gatech.edu/storage/user/3414/files/b70f8840-07d6-11e6-819c-e3ed00d0a76c)

## EL Wire ##
![EL Wire](https://cdn.sparkfun.com//assets/parts/4/5/1/3/10195-00.jpg)

The [EL Wire](https://www.sparkfun.com/products/10195) used for this project was from Sparkfun and 3 meters long. It needs an AC current to be powered so an inverter needs to be used. The [inverter](https://www.adafruit.com/products/448) used for this project takes in a 12V input and generates the alternating current needed. 

In order to power the EL wire, only the power and ground lines are needed as the wire is binary and only has an on or off state. Controlling the power to the wire with the GPIO of the ZedBoard the EL wire can be turned on or off, or set to blink by alternating the power on and off.

## Relay Circuit ##
![Beefcake Relay](https://cdn.sparkfun.com//assets/parts/6/3/9/0/11042-02.jpg)

A power relay was used for this implementation because the Zedboard does not have enough Voltage to power the EL Wire. The Zedboard has a max 3.3V output and that is not nearly enough. With the power relay, a low voltage signal, such as the output from our Zedboard, is able to act as a control signal to a switch. This allows a higher power source to be inputted to our inverter and controlled. 

The power relay connects the power supply and the 12V inverter for our EL Wire. When ever the control signal turns high from our Zedboard, the NPN transistor in the relay connects to ground, allowing current to flow to the inverter. The power relay itself needs 5V which can be obtained from the buck regulator circuit.

## Wiring ##

To wire the circuit, connect the inverter to the EL Wire first. Then connect the power supply to the input of the relay and the inverter to the output of the relay. The wire from the FPGA is determined by the mapping to the FPGA. For example, Y10 and AA9 mapped to JA3 and JA4.

![Testing relay and EL Wire](https://github.gatech.edu/storage/user/3414/files/d315efd4-07db-11e6-8d41-61d8e869a928)

The relay is designed with an 'output' side, and an 'input' side. The output side consists of the load and normally open pins. The load pin should be connected to the desired output. In case of the initial release, this means that load should be connected to the EL inverter's positive wire. The normally open pin should be connected to the desired output voltage and current, for our use it is connected to the 12V rail.

![Power Relay Connections](https://github.gatech.edu/storage/user/5023/files/32bb3e34-0adf-11e6-925f-4169a2ce952c)

The input side of the relay consists of three pins, the 5V, control, and ground. Normally these would be connected as indicated, however because the relay is a 5V logic control switch, and the ZedBoard can output a maximum of 3.3V from the GPIO blocks, a voltage shifter will be needed to control the relay. Because of this, the 5V, and control pins on the relay should be connected to the 5V rail.  The ground pin should be connected to the collector side of the NPN transistor. The base of the transistor is controlled by the GPIO out of the FPGA, and the emitter closes the circuit connected to common as shown below.

![Power Relay Diagram](https://github.gatech.edu/storage/user/5023/files/8a1c0df0-0b1d-11e6-936c-b5e303d8a9fd)

## Controlling Feedback System ##

Controlling the feedback system is relatively simple. All that needs to happen is to turn the GPIO output on or off. This can be done by poke commands. The poke command is simple and only has two arguments, the address where you are poking and the value you want to give it. To find the address of the GPIO, you would have to go to the block design and then the address editor for the project.

![](https://github.gatech.edu/storage/user/3414/files/b6e5956c-07d6-11e6-90e3-fefe03da1173)

Since the GPIO is using axi_gpio2, the base address would be 0x4122_0000. This will be used for the peek and poke. Now with the address, peeking and poking is easy. Also, be sure to get rid of the underscore in the address when using the address. For example:

```
poke <address> <value>

poke 0x41220000 0x0001
```

This poke's the address 0x41220000 with the value 0x0001.  This would output a 1 to ext_led[0]. If I wanted to output 1's to both ext_led[0] and ext_led[1], I would do:

```
poke 0x41220000 0x0003
```

This is because 3 in binary is 11, which means that the 0th and 1st bits would turn on for ext_led. 

To turn it off, just poke the address with 0's.

### Accessing Peek and Poke in None Petalinux rootfs ###

Because peek and poke are proprietary to the petalinux rootfs build, they will need to be ported to any other rootfs used on the FPGA. The .c and .o files can be found in the /bin folder of the petalinux rootfs. These can be copied by building a baseline project with the petalinux rootfs set to the initramfs mode, and then the files can be copied off the board once booted. 

Otherwise, after building the project with the rootfs set to initramfs, a directory is created under the project folder located at, 

    /<petalinux project folder>/build/linux/rootfs/apps/peekpoke

All of the necessary .c files are located in the peekpoke folder. The folder can be copied to the new rootfs on the SD card, and after booting from the SD card, the files can be accessed. If the current working build is being used, a cross compiler should already be available, otherwise use the package manager to download a compiler. The next steps assume that gcc is available. After accessing the SD card and navigating to the /peekpoke folder, recompile the files to match the version of linux that is currently being used by running the commands:

```
g++ -c peek.c peek
g++ -c poke.c poke
g++ -o peek.o peek
g++ -o poke.o poke
```
Not that the peek and poke files have been recompiled under the correct version, they can be run using the bash `./poke 0x----0000 0xffff` or `peek 0x----0000`. The peek command is used with the registry of the location that would like to be viewed, peek ADDR, and poke is used by the command and arguments, poke ADDR VAL.

It may be advantageous in the future to access the GPIO outputs in a more direct method instead of using the peek and poke. [Issue #150](https://github.gatech.edu/llerner3/vip/issues/150) has additional information, and below are some of the materials listed which may be helpful.

https://www.kernel.org/doc/Documentation/gpio/sysfs.txt
http://falsinsoft.blogspot.com/2012/11/access-gpio-from-linux-user-space.html
http://elinux.org/GPIO
http://elinux.org/CI20_GPIO_LED_Blink_Tutorial
http://www.wiki.xilinx.com/Linux+GPIO+Driver

## Application ##
For use in other applications, a python script could be easily used. Using the [subprocess](https://docs.python.org/2/library/subprocess.html) module, anyone could write a script to simplify the process of turning the feedback system on or off. The subprocess module allows python to spawn new processes which can be used to run the poke commands.

```
import subprocess

e = 'poke 0x41220000 0x0001'
subprocess.call(e, shell=True)

```

## Future Updates ##
Multiple different types of LEDs were considered to be used, but EL Wire was chosen for it's simplicity. There are also LED strips that are already bought. [LED Strip 1](https://www.superbrightleds.com/moreinfo/rgb-bars-and-strips/outdoor-led-light-strips-with-multi-color-leds-weatherproof-led-tape-light-with-9-smdsft-3-chip-rgb-smd-led-5050/1472/#/tab/Specifications) [LED Strip 2](https://www.adafruit.com/products/2824)

These however are more complicated to control and require more than just a basic on and off. The LED strips have built in micro-controllers allowing for multiple color output. Because of this the LED Strips require 2 data wires as well as power lines to control. LED's draw a greater current than the EL Wire, and every few meters the strips will have to be reconnected to the voltage output of the power supply to prevent voltage drop across the LEDs.