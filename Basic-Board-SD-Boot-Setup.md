## Table of Content
1. [Purpose](Basic-Board-SD-Boot-Setup#purpose)
2. [SD Card Setup](Basic-Board-SD-Boot-Setup#sd-card-setup)
3. [Adding Modules via FTP](Basic-Board-SD-Boot-Setup#adding-modules-via-ftp)
4. [Board Setup](Basic-Board-SD-Boot-Setup#board-setup)
5. [Serial Communication Setup (Linux)](Basic-Board-SD-Boot-Setup#serial-communication-setup-linux)

## Purpose ##
The purpose of this page is to demonstrate how to setup the Zedboard. It entails how to initially setup the SD card with the appropriate files as well as how to establish the serial connection to the board.

## SD Card Setup ##
The first step in setting up the Zedboard is to place the correct files onto a removable FAT32 formatted SD card. To boot, the system requires a BOOT.BIN file which contains a First Stage Boot Loader, the Xilinx open source boot loader, U-boot, and other files. Additionally, the Image.ub file which contains the Peta Linux kernel, the device tree blob, and the minimal rootfs. For this project, these two files can be found at [Code Base](https://github.gatech.edu/llerner3/vip/tree/master/GDproject_1/linux).

### Boot Including rootfs ###
To be able to include a non-petalinux standard rootfs system, the SD card must be partitioned to include three partitions. A leading 4mb partition, 100mb fat32 partition named BOOT, and the remaining space in the rootfs ext4 partition. **It is possible to boot without the leading 4mb partition but is not recommended as it can possibly lead to boot issues.** 

In order to setup the leading partition gparted can be used, which is accessible through the apt package manager.

    sudo apt-get install gparted #install gparted
    sudo gparted #open gparted

Some common steps when using the VM and gparted:

    Change location to sd card, (/dev/sdb on my machine.)
    right click -> unmount
    right click -> delete 

    Once the SD card has been partitioned you should see four entries:
    unallocated
    fat32
    ext4
    unallocated

    Hit check mark to make changes. Hit yes.

Once the card is formatted correctly, place the BOOT.bin and Image.ub files onto the BOOT partition, and extract the the rootfs tar files onto the rootfs partition.

The Current working standard OS: [gen-des-ubuntu-v1.0](https://github.gatech.edu/llerner3/vip/tree/master/gen-des-ubuntu-v1.0) details

If you want to know how to create a custom rootfs, that can be found [here](General-Design-Setup-Instructions#booting-with-non-xilinx-rootfs).

## Adding Modules via FTP ##

[Adding Modules via FTP](General-Design-Setup-Instructions#adding-modules-via-ftp)

## Board Setup ##

To boot from the SD card, the board needs to be initialized with the appropriate switch settings as well as the appropriate shorted connection as shown in the image below:

![alt text](images/general_design/Basic_Board_SD_Boot_imgs/BoardLayout.jpg "Board Layout")

Set the jumpers on the ZedBoard as follows:
* MIO 6: set to GND
* MIO 5: set to 3V3
* MIO 4: set to 3V3
* MIO 3: set to GND
* MIO 2: set to GND
* VADJ Select: Set to 1V8
* JP6: Shorted
* JP2: Shorted
* All other jumpers should be left unshorted

![alt text](images/general_design/Basic_Board_SD_Boot_imgs/MI0pins.jpg "MI0 Pins")

Close up of the MIO pins.

For more information regarding what these pins do: [Board Layout](https://www.digilentinc.com/Data/Products/EMBEDDED-LINUX/ZedBoard_GSwEL_Guide.pdf)

Lastly, ensure that the power connector is plugged in, the power switch is enabled, and that the USB is cable is connected to the micro-USB UART connector. If connected correctly, you should see the power LED lit green as well as the blue DONE LED lit.
 
## Serial Communication Setup: Linux ##

After setting up the board and connecting your computer to the UART connector, power on the device and look for available serial connection by the command:
   
    sudo dmesg | grep "tty"

This will display all the available serial connection and display the appropriate connections. In my case, the Zedboard was listed as ttyACM0:

![alt text](images/general_design/Basic_Board_SD_Boot_imgs/dmesg.png "MI0 Pins")

To connect to the board, Screen is used to communicate with the serial connection. Screen is a serial terminal emulator, and if you don't have it on your machine, it can be installed with the following command:

    sudo apt-get install screen

For the screen command, pass in the serial device that was discovered from the previous command. By default, the serial connection runs at 115200 baud. Connect to the device by running the follow command:

    sudo screen /dev/<Your Device> 115200

Press enter and then press enter one more time to initialize the connection. You should now be prompted by the U-Boot-PetaLinux prompt:
    
![alt text](images/general_design/Basic_Board_SD_Boot_imgs/uboot.png "U-Boot")

Start the boot process by typing in: 

    boot

and the boot up process will start. Once completed, you will be directed to a login screen:

![alt text](images/general_design/Basic_Board_SD_Boot_imgs/successfulboot.png "Successful Login")

The default login for the user is "_root_" and the password is also "_root_". If you followed the previous steps correctly, you will have successfully logged into the machine as root!