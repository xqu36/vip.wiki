# Getting Started
Welcome to the VIP Configurable Computing & Embedded Systems Class! The majority of development for this class is done using Xilinx's tools for FPGA design. This includes Vivado, the Xilinx SDK, and PetaLinux. Vivado is a software tool used to integrate hardware components from sources such as block diagrams and hardware description language into a design that is then compiled into a bitstream used to configure the FPGA. The Xilinx SDK is used to create embedded applications for the ZYNQ microprocessor. PetaLinux is Xilinx's Linux distribution which runs on the development computer and is used to build PetaLinux for Xilinx silicon. These programs are available in a virtual machine image that can be installed on your computer.

## Obtaining the Virtual Machine
Presently, the development virtual machine is available in a .ova archive for use with Oracle's VirtualBox. The file is rather large, at about 30GB, so take the size into account when deciding where you will install it. There are a few options to obtain the image:
* Manually transfer the image to a USB drive from the computer in the VIP classroom
    * The file is located in the directory ```/shares/```
    * Note: Do not use a drive that is FAT formatted. FAT does not support files larger than 4GB and the VM archive is much larger than this limit.
* Use scp to copy the file from the VIP computer over a network connection
    * You must be connected to the Georgia Tech VPN (anyc.vpn.gatech.edu) to connect to the VIP machine
    * From a terminal with scp installed,

```scp YOUR_USERNAME@configlab2.vip.gatech.edu:/shares/VIP_CCES_Development_VM.ova /PATH_TO_DOWNLOAD```

## Installing the Image
Once you have completed the previous steps and obtained the archive, it can be installed. To use it, you must download and install VirtualBox, an open-source virtual machine environment provided by Oracle. When this is done, the downloaded virtual machine can be imported by opening VirtualBox and using the File->Import Appliance dialogue. Select your downloaded file called ```VIP_CCES_Development_VM.ova``` and begin the import process.

## Using the Virtual Machine
Once the appliance has been imported to VirtualBox it can be run by selecting it from the menu and then clicking on the green arrow. The virtual machine will boot to the Ubuntu Unity desktop. Follow the instructions in the README.txt file located on the desktop.


# Troubleshooting
## Screen resolution issues
Oracle provides software called the "Guest Additions" that provides better support for screen resolution, shared devices, and shared disk usage between the host and guest (Virtual) machines. This software is already installed but does not fully work with Ubuntu's installation of the X windows system so screen resolution options are limited. It can be frustrating to use a GUI tool like Vivado without enough screen real estate. If you can not get anything better than 800x600, then do the following:

1. Open a terminal to enter ```sudo xdiagnose``` and provide your password
2. A small window will open. Make sure that your settings match the following image:

![XDiagnose Settings](images/xdiagnose_settings.PNG)

3. Click on the apply button and then restart your virtual machine.
4. Open the System Settings, open the Displays pane, and choose a higher resolution from the menu.

### Last Ditch Fix
1. Click the VM's window and click on the devices menu
2. Select the Insert Guest Additions CD image
3. Wait for the machine to load the CD disk into the machine
4. Click the popup window that asks if you would like the install the Guest Additions
5. Once completed, restart the machine.
The full screen issue should be resolved after restart