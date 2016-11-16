_**IN PROGRESS**_

#Introduction

The Zedboard Zynq-7000 FPGA has the capability to interface with many technologies and formats of data transfer, including HDMI, VGA, XADC (analog to digital buses), and many more as detailed in this block diagram:


![alt text](images/general_design/zedboard_module_integration/zedboard_bdf.JPG "Zedboard BDF")

Configuring these takes a bit of work though. This guide will take you from modifying the FPGA hardware with Vivado to integrating that change into Petalinux, the software. We will use the Audio I2S bus as an example, but the process will be similar for the other ports as well.

1. Add IP to block diagram
2. Synthesize, avoid common errors
3. export bitstream
4. configure petalinux
5. change device tree
6. boot
7. get it to work with drivers
