_**IN PROGRESS**_

## Introduction

The Zedboard Zynq-7000 FPGA has the capability to interface with many technologies and formats of data transfer, including HDMI, VGA, XADC (analog to digital, digital to analog modules), and many more as detailed in this block diagram:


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

The before doing anything, clone the master project from Github and build it using the build script in the /fpga/build folder. **This must be done on a machine that has Vivado installed, since the build script uses it.** This can be done by navigating to the build folder and running these commands:

`chmod +x build.sh`

`./build.sh`

Don't try to run the build script with sudo permissions because the project will become read only when you try to open it in Vivado. You can do this on the Virtual Machine or on the ConfigLab computer in the VIP lab. You can also install Vivado on your native machine, which would be much faster and beneficial if you think you're going to need to synthesize frequently. See the  After building the project, launch Vivado and open the **zedboard_baseline.xpr in the /hw/project/** folder. This is the project you will be working on.

### Adding IP Cores


![alt text](images/general_design/zedboard_module_integration/zedboard_i2s_full.png "Baseline BDF")

Each of the blocks there is a compilation of logic gates (NOT, NAND, NOR, OR, etc.) that accomplish a certain goal. They are called IP (intellectual property) cores. Xilinx really only provides the hardware and a few specific IP cores; they don't provide (for free, at least) the IP cores to interface with all the hardware on their board. Luckily, we were able to find a Zynq Zybo project that also used the AU1761 chip, which included the IP for it.

You need to be careful that the IP that you use doesn't make trivial, no-OS use of the hardware. Some users make custom IP cores and then write C/C++ code that works independent of an OS, which is, in our case, Petalinux. We need an IP that has support for an OS, and this one does. An example of a user that made IP cores **without** OS support is [here](https://embeddedcentric.com/adc-dac-and-digital-audio-processing/).



### Synthesis, Implementation, and Generating Bitstream

Start Vivado with the commands [here](https://github.gatech.edu/llerner3/vip/wiki/getting_started_vivado_v2), then take your IP core folder that you have downloaded and place it in the IP folder of the class project folder - /fpga/hw/ip_repo/. Then in Vivado, go to Project Settings under Project Manager in the left sidebar, go down to IP, then to go to the Repository Manager Tab. Hit refresh at the bottom; now Vivado should recognize that you have added an IP.

Open the block diagram, right click anywhere, and hit add IP. Search for the IP you just added (should be the name of the folder). If it doesn't show, you might need to go into the IP core folder that you added and run the `make` command. This essentially builds the IP for use. Refresh the Repository Manager if you do this. I did not have to do that though, because the IP I found, called axi_i2s_adi was already built.


### Petalinux
Now that you have your bitstream file, follow this tutorial to get the SD card setup. The goal is to create a Petalinux image based on the hardware description that Vivado has exported. You'll modify the device tree so that Petalinux will actually recognize the change you made in the hardware, and then you will install the proper drivers after it does recognize it.

#### Driver installation
