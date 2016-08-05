#Introduction
The purpose of this document is to outline the events that occurred in the build/deployment of the Alpha 1.0 release. This page is not intended as a full-proof mechanism for recreating the build process but rather a historical repository of potential debug information, pitfalls, and explanation for future semesters. The remainder of the document covers events of the first release that occurred on June, 2016.

##General Feelings of First Deployment
![June Jay's Summer](http://i3.kym-cdn.com/photos/images/original/000/962/640/658.png)

##Build Script Modifications
As of currently, the default build script assumes that the individual is targeting a single BOOT.bin file that contains the first stage bootloader, the bitstream, U-boot, the device tree blob rather than building the BOOT.bin and the image.ub. This was done to ensure the success of the Remote Firmware Update which relies on a modified U-boot to rewrite the QSPI with the new version depending on the version number. The modified U-boot is not backwards compatible with SD boot. To rectify this issue, the --separate (-sep) command was added to the build script. Adding this parameter to the build script causes the build process to use the default U-boot as well as automatically alter the appropriate configuration files. When used, it will generate a BOOT.bin and image.ub that can be used for SD card boot.
###BIF Modifications
To support remote firmware updates and secure boot features, the BOOT.bin has been condensed into a single package that combines the original BOOT.bin containing the first stage boot loader, the bitstream, and U-Boot and the image.ub which contained the kernel and the device tree blob. To do this, the BIF provided to the build script has been altered to match the alterations to U-Boot which relies on the FSBL loading the kernel and DTB into RAM rather than having U-Boot's boot command load the partitions. Full modifications can be seen [here](https://github.gatech.edu/llerner3/vip/blob/master/fpga/sw/mkboot/boot_packaged.bif).

##U-Boot Modifications
As a temporary stop gap measure to address the glaring issue of solely relying on the version number to verify new firmware images, the version number was encrypted and inserted into the boot header prior to deployment. In order to place an encrypted version number into the boot header, an AES library was added to U-Boot that is capable of decrypting 128-bit AES. Originally, we were intending to use the associated zynqaes and zynqrsa commands developed by Xilinx; however, as demonstrated by this post on the Xilinx forums https://forums.xilinx.com/t5/Embedded-Linux/Secure-boot-with-u-boot-on-Zynq/td-p/653540 as well as initial testing, these two commands would not be easily available without investing more time into debugging. The only source of documentation that made any mention was the secure boot (XAPP1175) and (XAPP1224) http://www.xilinx.com/support/documentation/application_notes/xapp1224-secure-system-update.pdf. It seems that there are hardware and software modifications necessary based on my vague error messages... Best of luck! For the stopgap generic AES approach, U-Boot looks at address 0x1312D64 in QSPI for the AES key. For practical use, the key was loaded into QSPI before deployment using the SD card. As a side note, the SDK will not overwrite the key in QSPI if the image does note exceed 20MB and if the the erase functionality is disabled at the menu. For a more detailed explanation of the U-Boot boot alterations, see https://github.gatech.edu/jnifong3/u-boot-xlnx-custom/commit/febbc8605c2108f49d7017d37a80e1a2db9e9a2a, the customized U-Boot release used for this deployment--primarily focus on the alterations in file https://github.gatech.edu/jnifong3/u-boot-xlnx-custom/blob/master/include/configs/zynq-common.h. For the future, it would be best to alter the zynq-common.h file to only display debugging information depending on the release of the build--food for thought. Lastly, to include the encrypted check version number into the user defined header field of BOOT.bin, assign_version.py was created to allow for a cross-platform solution to embed the text into the binary. Linux support for altering binaries is atrocious! To create the encrypted text, the version text was placed into a text file, loaded into U-Boot, encrypted using the AES command with the desired key, and saved into memory for extraction.
###[cmd_check_version.c](https://github.gatech.edu/jnifong3/u-boot-xlnx-custom/blob/master/common/cmd_check_version.c)
This script was altered to point to a zero offset rather than a predefined offset into the BOOT.bin. This was done to complement the version number encryption process.
NOTE: The pre-included AES does not use an IV to increase entropy in the search space. If we continue to use this method moving forward, work needs to go into altering cmd_aes.c to enable an IV functionality.

##Petalinux Environment Settings.
###Cronjob
###Security
###USB Driver Update
After initial testing, the Edimax USB wireless dongles exhibited undesirable qualities such as a high frequency of dropped packets and extreme latency. To rectify the issue, we replaced the original driver with an updated driver. The process to replace the originals drivers:

1. Build the drivers found at https://github.com/pvaret/rtl8192cu-fixes.git. This is done by executing the following command:
  *    make ARCH=arm CROSS_COMPILE=arm-xilinx-linux-gnueabi- -C /home/ctisl/workspace/zynq/git/vip/vip/fpga/sw/petalinux/zedboard-baseline/build/linux/kernel/xlnx-4.0/ M=/home/ctisl/workspace/zynq/git/rtl8192cu-fixes  modules
2. Once built, move 8192cu.ko in to the folder /lib/modules/4.0.0-xilinx/kernel/drivers/net/wireless/rtlwifi and rename it rtl8192.
3. In the file /etc/udev/rules.d/70-persistent-net.rules, Remove all existing entries associated with rtl8192cu
4. Move 8192cu_disable_power_management.conf from the previously build git repo and place it in /etc/modprobe.d/
5. Copy 8192cu_disable_power_management.conf (not move) to the same directory and prepend rtl to the name.
6. Execute the commands rsync and reboot
7. Verify that it is working by viewing the files (cat) /sys/module/8192cu/parameters/rtw_power_management and /sys/module/8192cu/parameters/rtw_ennubus and seeing that they are both set to zero 

##New Scripts
###[getCertificate.sh](https://github.gatech.edu/llerner3/vip/blob/master/fpga/sw/scripts/OS_Scripts/getCertificate.sh)
New script designed to handle fetching updated SSL certificates. Similarly to the firmware update process, the script downloads the latest SSL certificate that will be used for communication between the nodes and the back-end server. This is not an ideal solution for trusting incoming data. More research needs to be done in this area.
###[assign_version.py](https://github.gatech.edu/llerner3/vip/blob/master/fpga/build/assign_version.py)
New script written to handle the binary modification process of inserting text into completed, version-marked BOOT.bins. This script will take in either raw terminal input or file input and place the data into the user defined header field of the BOOT.bin. For usage information, simply type ./assign_version.py -h.       

##Dealing with the city of Atlanta...
###Internet Access
To connect to the city of Atlanta network, the city will provide Cisco routers operating via 4GLTE. Unfortunately, all attached devices must have their MAC addresses white listed before they can be deployed on the network. This requires prior approval and communications between VIP and the city of Atlanta. 
###Deployment
###Physical Setup