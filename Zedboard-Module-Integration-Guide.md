_**IN PROGRESS**_

## Introduction
(Warning - this is a pretty thick tutorial and assumes some minimal hardware/FPGA/2031 knowledge.)

The Zedboard Zynq-7000 FPGA has the capability to interface with many technologies and formats of data transfer, including HDMI, VGA, XADC (analog to digital, digital to analog modules), and many more as detailed in this block diagram:


![alt text](images/general_design/zedboard_module_integration/zedboard_bdf.JPG "Zedboard BDF")

Configuring these takes a bit of work though. This guide will take you from modifying the FPGA hardware with Vivado to integrating that change into Petalinux, the software. We will use the ADAU1761 Audio I2S module as an example, but the process will be similar for the other ports as well.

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

Once you place the block in, Designer Assistance should be available at the top of the block diagram. If it is, click "Run Connection Automation"; if not you will have to connect more of signals by yourself. To know how to wire the block into the diagram, you're going to have to do a combination of reading documentation and figuring out which pins are needed as well as using examples. The Zybo project that the I2S came from had it wired a certain way, so for the most part I copied that but changed a few pins to what was in the Zedboard documentation.

For example, here are the Zybo pin assignments for the I2S:


![alt text](images/general_design/zedboard_module_integration/zedboard_pins.png "Baseline BDF")


and here are the Zedboard pin assignments for the same chip:

![alt text](images/general_design/zedboard_module_integration/zedboard_connectors.png "Baseline BDF")

To connect the pins properly, you need to know exactly how your module works. The I2S block is going to be a part of the I2C protocol, which you can read about [here](https://learn.sparkfun.com/tutorials/i2c). Sometimes it will be a slave (will receive data) and sometime it will be a master (will send data).

Looking at the two pin tables, they don't exactly match up. For example, the Zybo specifies both playback and record channel clocks, which are both connected to the LRCLK port on the Zybo. The Zedboard only specifies one Left-Right Clock (AC-GPIO3). Also, the Zedboard specifies both a SPI (serial peripheral interface, first two rows of the Zedboard pin assignments) and I2C interface (last two rows) to transfer data between the processing core and the I2S core. We want to use I2C, so I won't work with the SPI pins. (Note: to actually create the pins, like the GPIO1,3,2 below, right click the port on the block and click "Make External").

![alt text](images/general_design/zedboard_module_integration/i2s_block.png "Baseline BDF")

Most connections will be specific to your project, so you will have to look at the datasheet for the module you are implementing and other online resources. But a few general tips are if a block has clocks, it is usually connected to the FPGA's clock (all the clocks on the left of the axi_i2s_adi are connected), and the same goes for reset signals. The ADAU1761 is a bit different in that the DATA_CLK_I is controlled by a separate clock, but that may or may not be the case for your block. Also, this core uses DMA (direct memory access) to communicate with the central processing core, but again, that might be different depending on your project.

After the connections are done, you will need to regenerate the top level wrapper. This can be done by going into the sources tab in the window to the left of the block diagram, going underneath zedboard_baseline_wrapper, right clicking zedboard_baseline_i, and clicking create HDL wrapper. It will ask you if you want to let Vivado manage the wrapper or to copy the wrapper - hit copy then hit overwrite.

![alt text](images/general_design/zedboard_module_integration/regenerate_wrapper.png "Baseline BDF")

Regenerating the wrapper will cause the HDL code to recognize that you have added new I/O pins, and the code will reflect that. **This is very important!** If you don't do this you wont be able to synthesize properly.

By wiring the block diagram, you told Vivado where the signals should go, but you didnt tell it which physical pins on the Zedboard are attached to which signals. The constraints file is where you'll handle that. Open up the ZED_Master.xdc under constraints, and you'll see lots of code, most of it which looks like this:

`set_property PACKAGE_PIN Y8  [get_ports {AC_GPIO0}];  # "AC-GPIO0"`

`set_property IOSTANDARD LVCMOS33 [get_ports {AC_GPIO0}]`

`set_property PACKAGE_PIN AA7 [get_ports {AC_GPIO1}];  # "AC-GPIO1"`

`set_property IOSTANDARD LVCMOS33 [get_ports {AC_GPIO1}]`

and so on. The syntax is pretty self explanatory -- notice in the first line how we are setting property PACKAGE_PIN Y8 to AC_GPIO0 -- this is exactly what the documentation above had. The Zedboard's Y8 pin IS one of the ADAU1761's GPIO pins. The second line just sets the pin voltage to 3.3 (CMOS standard 3.3), which is often times the case but may be different for some pins. I have shown only two pin assignment lines, but in fact there are five more in my case. Again, your's will probably be different. Most vendors provide this code as well, if they do give an example.

Now you are finally ready to synthesize! Save the project and hit synthesize on the left hand side. Before you can get a working hardware output, you will need to successfully synthesize, then run implementation. Synthesis basically makes sure that the constraints check out and everything is connected properly/there are no signals that break top level design rules. Implementation will then actually place/fit/route the pins and do timing and power analyses to make sure the signals work properly. If you have any critical warnings or errors in either synthesis or implementation, stop and figure it out or get help. (Post on issues and tag Mike).


### Petalinux
Now that you have your bitstream file, follow this tutorial to get the SD card setup. The goal is to create a Petalinux image based on the hardware description that Vivado has exported. You'll modify the device tree so that Petalinux will actually recognize the change you made in the hardware, and then you will install the proper drivers after it does recognize it.

#### Driver installation
