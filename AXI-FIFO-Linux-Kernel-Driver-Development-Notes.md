## Table of Contents ##

1. [Xilinx AXI Streaming FIFO Device Driver Development](General-Design-Setup-Instructions#xilinx-axi-streaming-fifo-device-driver-development)
 2. [Linux Character Device Driver Basics](linux-character-device-driver-basics)
 3. [Understand AXI FIFO User Manual](understand-axi-fifo-user-manual)
 4. [AXI FIFO Driver Testing](axi-fifo-driver-testing)
 5. [General Reference](general-reference)



## Xilinx AXI Streaming FIFO Device Driver Development ##
 (Reference: Research Linux Kernel Driver Implementation for AXI Streaming FIFO # 73)

### Linux Character Device Driver Basics ###

The canonical resource for Linux Kernel Driver development is the LDD3 book. Although this resource is targeted to the Linux 2.6 kernel, it is still highly relevant to our Linux 4.0 kernel in Petalinux 2015.4. There may be a few changes to implementation details, however the spirit and general structure remains the same. This specific chapter from LDD3 will tell you about the basic components in a character device driver:

https://lwn.net/Kernel/LDD3/


####As an exercise:####

http://derekmolloy.ie/writing-a-linux-kernel-module-part-1-introduction/

http://derekmolloy.ie/writing-a-linux-kernel-module-part-2-a-character-device/

####Xilinx Training for Linux Device Driver####

Here is a slide deck given during Xilinx Training specifically for Linux Device Driver development. It specifically discusses Driver Development within Petalinux (which is the Operating System we are using). It also discusses character device files which is the type of driver we will want to implement.


https://forums.xilinx.com/xlnx/attachments/xlnx/ELINUX/11786/2/drivers-sessions1-2-public.pdf


### Understand AXI FIFO User Manual ###

http://www.xilinx.com/support/documentation/ip_documentation/axi_fifo_mm_s/v4_1/pg080-axi-fifo-mm-s.pdf


####How to understand the user manual?####

1. Understand the Design Flow

It’s important for you to understand the general design flow before developing the driver. The entire design flow is specified in the "Programming Sequence" section, starting on page 36 in the user manual. It's provided as pseudo code that goes through "Power-up", "Transmit a Packet" and "Receive a Packet". The pseudo code looks at FIFO functionalities from a high-level and can then be implemented by the functions written to access low-level addresses in the FIFO module. 

2. Understand the Register Space

A list of register names and descriptions are listed in "Register Space" section, on page 20 of the user manual. Each register is 32 bit long and each bit serves different functionalities. Individual register's bit definition and access right are defined and explained on the following pages.

### AXI FIFO Driver Testing ###

Place holder.

### General Reference ###

Product documentation for AXI Steaming FIFO:

http://www.xilinx.com/support/documentation/ip_documentation/axi_fifo_mm_s/v4_1/pg080-axi-fifo-mm-s.pdf

More Linux Device Driver resources:

http://free-electrons.com/doc/training/linux-kernel/linux-kernel-slides.pdf

http://derekmolloy.ie/writing-a-linux-kernel-module-part-1-introduction/

http://derekmolloy.ie/writing-a-linux-kernel-module-part-2-a-character-device/
