## Table of Content
1. [Purpose](Basic-Board-SD-Boot-Setup#purpose)
2. [SD Card Setup](Basic-Board-SD-Boot-Setup#sd-card-setup)
3. [Board Setup](Basic-Board-SD-Boot-Setup#board_setup)
4. [Serial Communication Setup (Linux)](Basic-Board-SD-Boot-Setup#serial-communication-setup:-linux)

## Purpose ##
The purpose of this page is to demonstrate how to setup the Zedboard. It entails how to initially setup the SD card with the appropriate files as well as how to establish the serial connection to the board.

## SD Card Setup ##
The first step in setting up the Zedboard is to place the correct files onto a removable FAT32 formatted SD card. To boot, the system requires a BOOT.BIN file which contains a First Stage Boot Loader, the Xilinx open source boot loader, U-boot, and other files. Additionally, the Image.ub file which contains the Peta Linux kernel, the device tree blob, and the minimal rootfs. For this project, these two files can be found at [Code Base](https://github.gatech.edu/llerner3/vip/tree/master/GDproject_1/linux). 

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
