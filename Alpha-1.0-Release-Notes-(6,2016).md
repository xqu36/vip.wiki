#Introduction
The purpose of this document is to outline the events that occurred in the build/deployment of the Alpha 1.0 release. This page is not intended as a full-proof mechanism for recreating the build process but rather a historical repository of potential debug information, pitfalls, and explanation for future semesters. The remainder of the document covers events of the first release that occurred on June, 2016.

##Build Script Modifications
As of currently, the default build script assumes that the individual is targeting a single BOOT.bin file that contains the first stage bootloader, the bitstream, U-boot, the device tree blob rather than building the BOOT.bin and the image.ub. This was done to ensure the success of the Remote Firmware Update which relies on a modified u-boot to rewrite the QSPI with the new version depending on the version number. The modified U-boot is not backwards compatible with SD boot. To rectify this issue, the --separate (-sep) command was added to the build script. Adding this parameter to the build script causes the build process to use the default U-boot as well as automatically alter the appropriate configuration files. When used, it will generate a BOOT.bin and image.ub that can be used for SD card boot.

##U-Boot Modifications


##Petalinux Environment Settings
###Cronjob
###Security
###USB Driver Update

##New Scripts
###getCertificate.sh
###assign_version.py      

##Dealing with the city of Atlanta...