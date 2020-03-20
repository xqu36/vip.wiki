### How to Get a Box Up and Running (and look good doing it)

**Note:** Secure boot is currently broken in the build process! Therefore you can skip step 6 (since you will be building the box without secure boot).

**Before you begin, make sure to source xilinx and petalinux in your bash rc file. Commands [here](https://github.gatech.edu/llerner3/vip/wiki/Shell-Scripts#using-the-build-script)**

1) Format a clean SD card to have two partitions: BOOT and rootfs. We will not be using BOOT for booting, however. Mount the SD card on a linux machine in which you have root access. Note the mount point.

2) Retrieve the base ubuntu.tar.gz used for building the filesystem. This is the Ubuntu 14.04.3 tarball. Located in ```configlabserver:/shares/configlab/VIP/Ubuntu_Binary/ubuntu-core-14.04.3-core-armhf.tar.gz```. Place the tarball in the root location of the rootfs partition on your SD card.

3) On the linux machine (in which you have root permissions), run ```sudo ./build_rootfs.sh``` in ```fpga/sw```, with the appropriate arguments. The argument ```-t``` refers to the mount location of the SD card.

4) Build the BOOT.bin binary, using the ```fpga/build/build.sh``` script. However, this script needs to be set to executable along with the keygen script located in ```fpga/build/keygen/xilinx_keyfile_generator.sh``` first. Run this on a linux computer with Vivado and Petalinux properly installed. Make sure to include the -b flag to build the whitelist (located in the same directory as the build.sh file) into the BRAM. **Do not run this script as sudo or with the -s flag.** This script will build the HW and SW design and package it into a BOOT.bin. If you already have access to a pre-made BOOT.bin, note the file location. Building the binary is better explained in [[v1.1] Firmware Updates]([v1.1]-Firmware-Updates). You will need access to a file called ```keys.mem```. /u/jashmore6 is the current holder of this file. Follow all instructions in the above link. If there is a problem with this step, check the file permissions. Nothing should be owned by root. During this process, a pop-up for petalinux should appear. Just hit Exit -> Save.

4a) Note that this BOOT.bin is not put onto the SD card, but rather will be programmed into the QSPI Flash of your Zedboard.

5) With a build BOOT.bin, plug your Zedboard into the selfsame linux machine with Vivado installed. Open the Xilinx SDK (command line: ```xsdk &```). From there, create a new project with File->New->Other. Then select Xilinx->Hardware Platform Specification. For the baseline required to create the project, use the copy of [this](https://github.gatech.edu/storage/user/5026/files/8edd5d36-b59d-11e7-91c2-1c498b6e4c55) file you just created. Locate your BOOT.bin, and program the flash of the Zedboard (also detailed in [[v1.1] Firmware Updates]([v1.1]-Firmware-Updates) by going to Xilinx Tools -> Program Flash. The image file is your BOOT.bin.

6) After the BOOT.bin is programmed into the flash, there is a final step for making sure your box will boot. Move the AES key (aes_256_ascii.txt) into the BOOT partition of your SD card. This should be the only file there! Plug this SD card into the Zedboard. Connect your box to serial (PuTTY, Minicom, etc), and power the box on. Immediately hold the keys SHIFT+V+I+P to cancel autoboot. You will now be in a Uboot command prompt. Enter the following commands:
Boot move this into QSPI once autoboot is not interruptible. This key can only be obtained through Dr. Lerner or Mike. Place the key onto the fat partition SD card and then load the key with the following commands:
```    
    mmcinfo
    fatls  mmc 0:1
    fatload mmc 0:1 0x1000 key.txt
    sf probe
    sf write 0x1000 0x1312D64 0x20
```
This will write your AES key into the box's memory, and will enable your BOOT.bin to be bootable. Delete the key's txt file. 

7) Time to test if the box is working! Power on, still connected to serial, and observe that the scripts set_identity, software_setup, and setmac are mentioned in the startup text during boot. If they aren't, chances are they haven't been set to be executable, so if you see them fail to run, navigate to init.d and set the scripts to be executable with ```chmod +x```.

8) Ping 8.8.8.8 to make sure the internet works. Oh, and if you want to check the internet, connect an Ethernet cord to this bad boy.

9) Verify the folder /mnt/ramdisk/apps exists.

10) Testing software updates: ```cd``` into ```/etc/software_updates```. Run ```./getSoftwareUpdate.sh```. It should download the file ```new_softwareupdate.tar.gz``` into your current directory. Reboot. Go back into ```/etc/software_updates``` and verify that ```new_softwareupdate.tar.gz``` is gone, and ```software.tar.gz``` is in its place.

11) Make sure the cron jobs set up in the ```./build_rootfs.sh``` script are valid. They are located in ```/etc/cron.d```. Be extra sure that ```./getSoftwareUpdate.sh``` is run at some interval.

12) Party. You've done it.