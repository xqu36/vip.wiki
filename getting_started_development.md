# Getting Started
Welcome to the VIP Configurable Computing & Embedded Systems Class! The majority of development for this class is done using Xilinx's tools for FPGA design. This includes Vivado, the Xilinx SDK, and PetaLinux. Vivado is a software tool used to integrate hardware components from sources such as block diagrams and hardware description language into a design that is then compiled into a bitstream used to configure the FPGA. The Xilinx SDK is used to create embedded applications for the ZYNQ microprocessor. PetaLinux is Xilinx's Linux distribution which runs on the development computer and is used to build PetaLinux for Xilinx silicon. These programs are available in a virtual machine image that can be installed on your computer.

## Obtaining the Virtual Machine
At the moment, the development disk image is contained in a .ova archive for use with Oracle's VirtualBox. The file is rather large, at about ~GB, so take the size into account when deciding where you will install it. There are a few options to obtain the image:
* Manually transfer the image to a USB drive from the computer in the VIP classroom
* Use scp to copy the file from the VIP computer over a network connection
    * You must be connected to the Georgia Tech VPN (anyc.vpn.gatech.edu) to connect to the VIP machine
    * From a terminal with scp installed,

```scp YOUR_USERNAME@configlab.vip.gatech.edu:/shares/image_name.ova /PATH_TO_DOWNLOAD```

## Installing the Image
In the future, the development environment will be available as an installable Linux distribution. For now, it is a VirtualBox backup archive. To use it, you must download and install VirtualBox, an open-source virtual machine environment provided by Oracle. When this is done, the downloaded virtual machine can be imported by opening VirtualBox and using the File->Import Appliance dialogue. 
### Installing to Live USB
Coming soon...

## Using the Virtual Machine
Once the appliance has been imported to VirtualBox it can be run by selecting it from the menu and then clicking on the green arrow. The virtual machine will boot up to the Ubuntu login screen. Enter the default password 'reconfig' to log in and then follow the information in the README.txt file located on the desktop.