# Overview
To securely boot the Zedboard, a number of steps must be completed. It is assumed that at this point, a completed hardware design and software file system are available in a Vivado project. The steps to booting securely include creating a key, programming the key to the board, and then encrypting the bitstream and other boot files to use that key.

## Creating the Key
Note: Key generation is automated using the project's build script. In a terminal, navigate to PATH_TO_REPO/vip/fpga/build/ and enter ```sh build.sh -t=key```.

Xilinx device keys are programmed using files of the .nky format. The general layout of such a file is  

```
Device xc7z020;  
Key 0 12345678ABCDDCBA12345678ABCDDCBA12345678ABCDDCBA12345678ABCDDCBA;  
Key StartCBC 7115e9aa80085ea3ed65d26d3a8ab608;  
Key HMAC d293d51c6058430262b05521f8f67279c9abce27d5fcafcf839bbe1af46713cc;
```  



A [script](https://github.gatech.edu/llerner3/vip/blob/master/fpga/build/keygen/xilinx_keyfile_generator.sh) is provided that uses OpenSSL to generate the AES keys. The script creates a .nky file in the directory from which it is run. This file can then be used by BootGen to encrypt the boot files and by the Hardware Manager to program the battery-backed RAM on the Zedboard.

## Programming the Key
The keyfile must be programmed to the board in order to boot securely. From Vivado, launch the Hardware Manager, located at the bottom of the flow navigator in the panel on the left. Connect the Zedboard to the computer running Vivado via USB-JTAG port J17. Note that the jumper pins MIO[5] and MIO[4] must be set to 0 to be able to communicate with the board. Power on the Zedboard and it should appear in the Hardware Manger listing. It is possible you will need to right click the hardware server and refresh the listing. When the device (xcz7020 for Zedboard) appears, right click it and then click "Program BBR Key..." Choose the previously generated keyfile and the AES key should appear in the window. Click "Ok" and the key will be programmed to the board. A console message will verify this.

## Building the Secure Boot Image
Note: Secure boot build is automated using the project's build script. In a terminal, navigate to PATH_TO_REPO/vip/fpga/build/ and enter ```sh build.sh -t=boot -s```.

The secure boot image is built using Xilinx's BootGen. The settings for Vivado must be sourced to use BootGen. A .bif file must be passed to BootGen to specify which partitions should be encrypted. An example can be found [here](https://github.gatech.edu/llerner3/vip/blob/master/fpga/sw/mkboot/boot_secure.bif). Note that BootGen should be run from the directory containing the files to be included in the boot image. In our case, these files inlude a first-stage bootloader, an FPGA configuration bitstream, and a This file can now be used to boot a board with the BBRAM programmed with the same key used to generate BOOT.bin. See the [guide](https://github.gatech.edu/llerner3/vip/wiki/Basic-Board-SD-Boot-Setup) from General Design for instructions on the rest of the boot process. Keep in mind that if the board loses power (including being switched off), the BBRAM keys will be reprogrammed and the board will not boot with the generated BOOT.bin

## Anti-Tamper Features
To achieve a sufficient level of security the key must be made immune to retrieval by malicious parties. Since some possible attack vectors for key retrieval are side channels and interface protocol hacking the design of the sensor node should take these into consideration. It will be assumed for now that, while closed, the plastic case provides sufficient insulation against side channel analysis. However, once the case is opened and the Zedboard exposed, the possibility for side channel analysis increases exponentially along with the strength of side channel signals.

To mitigate such an attack, the key stored in the BBRAM must be cleared upon opening of the case. The ZedBoard system must be notified of and respond to this event by rebooting into a lockdown mode sanitized of all sensitive data. This allows for the system to continue to log events that occur after the tamper event while minimizing further damage and IP exposure.

The first step in implementing this scheme is to design a circuit that clears the BBRAM key following a tamper event. A tamper event can be detected by the opening of the case. A magnetic switch that opens a circuit when the case lid is opened could be used in parallel with a resistor-fuse series circuit to accomplish this when applied to the BBRAM power supply. When the magnetic switch opens, the current is forced to take the path through the resistor and the fuse will be blown. This creates an open circuit, cutting power to the BBRAM. Without power, a brief period of time elapses before the internal BBRAM energy drains. This removes the secure key from the system and prevents access to sensitive data through the chain of trust. A proposed design is shown below. Note that component values are NOT final.

[[images/anti_tamper.png]]