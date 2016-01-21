# Getting Started
Welcome to the VIP Configurable Computing & Embedded Systems Class! The majority of development for this class is done using Xilinx's tools for FPGA design. This includes Vivado, the Xilinx SDK, and PetaLinux. Vivado is a software tool used to integrate hardware components from sources such as block diagrams and hardware description language into a design that is then compiled into a bitstream used to configure the FPGA. The Xilinx SDK is used to create embedded applications for the ZYNQ microprocessor. PetaLinux is Xilinx's Linux distribution which runs on the development computer and is used to build PetaLinux for Xilinx silicon. These programs are available in a virtual machine image that can be installed on your computer.

## Obtaining the Virtual Machine
The development disk image is contained in a .ova archive. The file is rather large, at about ~GB, so take the size into account when deciding where you will install it. There are a few options to obtain the image:
* Manually transfer the image to a USB drive from the computer in the VIP classroom
* Use scp to copy the file from the VIP computer over a network connection
    * You must be connected to the Georgia Tech VPN (anyc.vpn.gatech.edu) to connect to the VIP machine
    * From a terminal with scp installed, 
      ```scp YOUR_USERNAME@configlab.vip.gatech.edu:/shares/image_name.ova /PATH_TO_DOWNLOAD_LOCATION```

## Installing the Image
The image available is a copy of Ubuntu 14 LTS with the Xilinx tools pre-installed. It can be installed as a dual-boot configuration, to a live USB, or to a virtual machine such as Oracle's VirtualBox. The instructions here will cover installing to a live USB or to a virtual machine.
### Installing to Live USB
### Installing to a Virtual Machine

## Using the Image