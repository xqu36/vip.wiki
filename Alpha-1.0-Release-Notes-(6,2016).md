#Introduction
The purpose of this document is to outline the events that occurred in the build/deployment of the Alpha 1.0 release. This page is not intended as a full-proof mechanism for recreating the build process but rather a historical repository of potential debug information, pitfalls, and explanation for future semesters. The remainder of the document covers events of the first release that occurred on June, 2016.

##Build Script Modifications
As of currently, the default build script assumes that the individual is targeting a single BOOT.bin file that contains the first stage bootloader, the bitstream, U-boot, the device tree blob rather than building the BOOT.bin and the image.ub. This was done to ensure the success of the Remote Firmware Update which relies on a modified U-boot to rewrite the QSPI with the new version depending on the version number. The modified U-boot is not backwards compatible with SD boot. To rectify this issue, the --separate (-sep) command was added to the build script. Adding this parameter to the build script causes the build process to use the default U-boot as well as automatically alter the appropriate configuration files. When used, it will generate a BOOT.bin and image.ub that can be used for SD card boot.

##U-Boot Modifications
As a temporary stop gap measure to address the glaring issue of solely relying on the version number to verify new firmware images, the version number was encrypted and inserted into the boot header prior to deployment. In order to place an encrypted version number into the boot header, an AES library was added to U-Boot that is capable of decrypting 128-bit AES. Originally, we were intending to use the associated zynqaes and zynqrsa commands developed by Xilinx; however, as demonstrated by this post on the Xilinx forums https://forums.xilinx.com/t5/Embedded-Linux/Secure-boot-with-u-boot-on-Zynq/td-p/653540 as well as initial testing, these two commands would not be easily available without investing more time into debugging. The only source of documentation that made any mention was the secure boot (XAPP1175) and (XAPP1224) http://www.xilinx.com/support/documentation/application_notes/xapp1224-secure-system-update.pdf. Best of luck! For the stopgap generic AES approach, U-Boot looks at address 0x1312D64 in QSPI for the AES key. For practical use, the key was loaded into QSPI before deployment using the SD card. As a side note, the SDK will not overwrite the key in QSPI if the image does note exceed 20MB and if the the erase functionality is disabled at the menu. For a more detailed explanation of the U-Boot boot alterations, see https://github.gatech.edu/jnifong3/u-boot-xlnx-custom/commit/febbc8605c2108f49d7017d37a80e1a2db9e9a2a, the customized U-Boot release used for this deployment. Lastly, to include the encrypted 

##Petalinux Environment Settings
###Cronjob
###Security
###USB Driver Update

##New Scripts
###getCertificate.sh
###assign_version.py      

##Dealing with the city of Atlanta...