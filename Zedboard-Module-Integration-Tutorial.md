_**IN PROGRESS**_

## Introduction

The Zedboard Zynq-7000 FPGA has the capability to interface with many technologies and formats of data transfer, including HDMI, VGA, XADC (analog to digital buses), and many more as detailed in this block diagram:


![alt text](images/general_design/zedboard_module_integration/zedboard_bdf.JPG "Zedboard BDF")

Configuring these takes a bit of work though. This guide will take you from modifying the FPGA hardware with Vivado to integrating that change into Petalinux, the software. We will use the Audio I2S bus as an example, but the process will be similar for the other ports as well.

## Table of Contents

1. Add IP to block diagram
2. Synthesize, avoid common errors
3. export bitstream
4. configure petalinux
5. change device tree
6. boot
7. get it to work with drivers

## Hardware

The before doing anything, clone the master project from Github and build it using the build script in the /fpga/build folder. **This must be done on a machine that has Vivado installed, since the build script uses it.** You can do this on the Virtual Machine or on the ConfigLab computer in the VIP lab. You can also install Vivado on your native machine, which would be much faster and beneficial if you think you're going to need to synthesize frequently. **(NEED TUTORIAL)** After building the project, launch Vivado and open the **zedboard_baseline.xpr in the /hw/project/** folder. This is the project you will be working on.

### Adding IP Cores


![alt text](images/general_design/zedboard_module_integration/bdf.png "Baseline BDF")

Each of the blocks there is a compilation of logic gates (NOT, NAND, NOR, OR, etc.) that accomplish a certain goal. They are called IP (intellectual property) cores. Xilinx really only provides the hardware and a few specific IP cores; they don't provide (for free, at least) the IP cores to interface with all the hardware on their board. The audio I2S chip was one of them. Luckily we were able to find two cores online at this website :

https://embeddedcentric.com/adc-dac-and-digital-audio-processing/

If we hadn't found the cores, we would have had to buy them or make our own by designing our own logic, which could have taken a while.

To add the IP cores, you must download them and then add them to the ip_cores folder. Then, in vivado...

### Synthesis, Implementation, Generating bitstream

After the IP cores have been added, the next step is to synthesize, implement, and generate the bitstream. Once you are done adding all the IP cores, hit synthesize on the left hand side...


### Petalinux
Now that you have your bitstream file, follow this tutorial to get the SD card setup. The goal is to create a Petalinux image based on the hardware description that Vivado has exported. You'll modify the device tree so that Petalinux will actually recognize the change you made in the hardware, and then you will install the proper drivers after it does recognize it.

#### Driver installation
