# Overview
To securely boot the Zedboard, a number of steps must be completed. It is assumed that at this point, a completed hardware design and software file system are available in a Vivado project. The steps to booting securely include creating a key, programming the key to the board, and then encrypting the bitstream and other boot files to use that key.

## Creating the Key
Note: Key generation is automated using the project's build script. In a terminal, navigate to PATH_TO_REPO/vip/fpga/build/ and enter ```sh build.sh -t=key```.

Xilinx device keys are programmed using files of the .nky format. The general layout of such a file is  

```Device xc7z020;  
Key 0 12345678ABCDDCBA12345678ABCDDCBA12345678ABCDDCBA12345678ABCDDCBA;  
Key StartCBC 7115e9aa80085ea3ed65d26d3a8ab608;  
Key HMAC d293d51c6058430262b05521f8f67279c9abce27d5fcafcf839bbe1af46713cc;```  

A [script](https://github.gatech.edu/llerner3/vip/blob/master/fpga/build/keygen/xilinx_keyfile_generator.sh) is provided that uses OpenSSL to generate the AES keys. The script creates a .nky file in the directory from which it is run. This file can then be used by BootGen to encrypt the boot files and by the Hardware Manager to program the battery-backed RAM on the Zedboard.

## Programming the Key
The keyfile must be programmed to the board in order to boot securely. From Vivado, launch the Hardware Manager, located at the bottom of the flow navigator in the panel on the left. Connect the Zedboard to the computer running Vivado via USB-JTAG port J17. Note that the jumper pins MIO[5] and MIO[4] must be set to 0 to be able to communicate with the board. Power on the Zedboard and it should appear in the Hardware Manger listing. It is possible you will need to right click the hardware server and refresh the listing. When the device (xcz7020 for Zedboard) appears, right click it and then click "Program BBR Key..." Choose the previously generated keyfile and the AES key should appear in the window. Click "Ok" and the key will be programmed to the board. A console message will verify this.

## Building the Secure Boot Image
Note: Secure boot build is automated using the project's build script. In a terminal, navigate to PATH_TO_REPO/vip/fpga/build/ and enter ```sh build.sh -t=boot -s```.

The secure boot image is built using Xilinx's BootGen. The settings for Vivado must be sourced to use BootGen. BootGen As of December 2015, this means using AES encryption for the FSBL and U-Boot. The bitstream encryption settings should be set to none as it was encrypted when generated. The image below shows the proper configuration:

![Create the bootloader](images/security_images/create_bootloader.png)

The result will be a BOOT.bin file output in the chosen directory. This file can now be used to boot a board with the BBRAM programmed with the same key used to generate BOOT.bin. See the [guide](https://github.gatech.edu/llerner3/vip/wiki/Basic-Board-SD-Boot-Setup) from General Design for instructions on the rest of the boot process. Keep in mind that if the board loses power, the BBRAM keys will be reprogrammed and the board will not boot with the generated BOOT.bin