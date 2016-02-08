# Overview
To securely boot the Zedboard, a number of steps must be completed. It is assumed that at this point, a completed hardware design and software file system are available in a Vivado project. The steps to booting securely include creating a key, programming the key to the board, and then encrypting the bitstream and other boot files to use that key.

## Creating the Key
Xilinx device keys are programmed using files of the .nky format. The general layout of such a file is  

```Device xc7z020;  
Key 0 12345678ABCDDCBA12345678ABCDDCBA12345678ABCDDCBA12345678ABCDDCBA;  
Key StartCBC 7115e9aa80085ea3ed65d26d3a8ab608;  
Key HMAC d293d51c6058430262b05521f8f67279c9abce27d5fcafcf839bbe1af46713cc;```  

A [script](doc/scripts/key_generation_zedboard.sh) is provided that can be run from any Unix machine with OpenSSL installed. The script creates a .nky file in the directory from which it is run. This file can then be used by Vivado to encrypt the bitstream and program the battery-backed RAM on the Zedboard.

## Encrypting the Bitstream
To encrypt the bitstream, a number of properties must be set in the constraints file. Open the project's .xdc file and ensure the following properties are set:

```#Encryption Settings
set_property BITSTREAM.ENCRYPTION.ENCRYPT Yes [current_design]
set_property BITSTREAM.ENCRYPTION.ENCRYPTKEYSELECT bbram [current_design]
set_property BITSTREAM.ENCRYPTION.KEYFILE $PATH_TO_KEYFILE$ [current_design]```

Save the changes and regenerate the bitstream, ensuring that no errors occur. Common errors could include an incorrect reference to the keyfile, so ensure that the path used to set the property is correct. The bitstream can now be exported to working directory where the boot image will be built by the Xilinx SDK by navigating to File -> Export -> Export Bitstream. The bitstream encryption can be verified by running the following line from your terminal:
```hexdump -C system_bitstream.bit```
The encrypted bitstream will appear completely random when printed out.

## Programming the Key
The keyfile must be programmed to the board in order to boot securely. From Vivado, launch the Hardware Manager, located at the bottom of the flow navigator in the panel on the left. Connect the Zedboard to the computer running Vivado via USB port J17. Power on the Zedboard and it should appear in the Hardware Manger listing. It is possible you will need to right click the hardware server and refresh the listing. When the device (xcz7020 for Zedboard) appears, right click it and then click "Program BBR Key..." Choose the previously generated keyfile and the AES key should appear in the window. Click "Ok" and the key will be programmed to the board.

## Building the Secure Boot Image
The secure boot image is built using the Xilinx SDK. Launch the SDK and then navigate to Xilinx Tools -> Create Zynq Boot Image. Add the boot files to the build in the following order:
* First Stage Bootloader (fsbl.elf)
* Bitstream (system_bitstream.bit)
* U-Boot (uboot.elf)
When adding the files, choose the appropriate encryption settings for the current design. As of December 2015, this means using AES encryption for the FSBL and U-Boot. The bitstream encryption settings should be set to none as it was encrypted when generated. The image below shows the proper configuration:

![Create the bootloader](images/security_images/create_bootloader.png)

The result will be a BOOT.bin file output in the chosen directory. This file can now be used to boot a board with the BBRAM programmed with the same key used to generate BOOT.bin. See the [guide](https://github.gatech.edu/llerner3/vip/wiki/Basic-Board-SD-Boot-Setup) from General Design for instructions on the rest of the boot process. Keep in mind that if the board loses power, the BBRAM keys will be reprogrammed and the board will not boot with the generated BOOT.bin