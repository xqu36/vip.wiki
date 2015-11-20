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
To be able to include a non-petalinux standard rootfs system, the SD card must be partitioned to include three partitions. A leading 4mb partition, 100mb fat32 partition named BOOT, and the remaining space in the rootfs partition. **It is possible to boot without the leading 4mb partition but is not recommended as it can possibly lead to boot issues.** 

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

[Ubuntu Core Releases](http://cdimage.ubuntu.com/ubuntu-core/releases/)

Any other formatting tool which allows for a leading empty partition should work fine as long as the listed partitions are found. Once the card is formatted correctly, place the BOOT.bin and Image.ub files onto the BOOT partition, and extract the the rootfs tar files onto the rootfs partition.

    sudo tar -C /media/<your name>/rootfs -xzpf <external-rootfs>.tar.gz
 
Now modify /etc/security/access.conf to add the Zynq's UARTs to the allowed list. 

    cd etc/security/
    sudo gedit access.conf

Copy and paste the following at the very bottom of the page:

    # Zynq's UARTs
    ttyPS0
    ttyPS1

Create the file /etc/init/ttyPS0.conf 

    cd ..
    cd init/
    sudo gedit ttyPS0.conf 

add following text to the file:

    # ttyPS0 - getty
    #
    # This service maintains a getty on ttyPS0 from the point the system is
    # started until it is shut down again.
    	 
    start on stopped rc RUNLEVEL=[2345] and (
    not-container or
    container CONTAINER=lxc or
    container CONTAINER=lxc-libvirt)
    
    stop on runlevel [!2345]
     
    respawn
    exec /sbin/getty -L -8 115200 ttyPS0

Add your kernel specific modules to the rootfs. If you do not know the exact name of your kernel, you must boot into an initramfs (the normal image.ub filesystem) and tar up the /lib/modules/<kernel> directory and save it to your system. Alternately, you can search the Petalinux project directory for your modules and install them into the new rootfs at /lib/modules/…

If this process does not work you will need to follow the Adding Modules sub section.

If you are working with Ubuntu Core you will need to add a user among other commands

[Follow this link to chroot](https://github.gatech.edu/llerner3/vip/wiki/Shell-Scripts#chroot)

[Chroot Source](https://askubuntu.com/questions/216621/how-to-add-user-to-separate-filesystem-armel)

Once you are chrooted use the following command.

    adduser <name>

If this is the first time you have chrooted into the system run the following commands:

    apt-get dist-upgrade
    apt-get update

Now is also helpful to add some utility to your rootfs, but the following steps are optional based on your needs

Add additional repositories for apt to use:

    echo "deb http://ports.ubuntu.com/ trusty main restricted universe multiverse" > /etc/apt/sources.list
    echo "deb http://ports.ubuntu.com/ trusty-security main restricted universe multiverse" >> /etc/apt/sources.list
    echo "deb http://ports.ubuntu.com/ trusty-updates main restricted universe multiverse" >> /etc/apt/sources.list
    echo "deb http://ports.ubuntu.com/ trusty-backports main restricted universe multiverse" >> /etc/apt/sources.list


Some things you might consider adding if you want to use the scripts for the sensors for the raspberry pi:

    sudo apt-get install i2c-tools
    sudo apt-get install python
    sudo apt-get install python-dev
    sudo apt-get install python-pip
    sudo apt-get install ntp
    sudo apt-get install ntp-simple
    sudo apt-get install ssh
    sudo apt-get install etc

If you add pip you will need to install these components

    sudo pip install Adafruit_Libraries
    sudo pip install python-smbus


## Adding Modules via FTP ##

You want to bind port 21 to some random port, e.g.

    $ petalinux-boot --qemu --kernel --qemu-args "-redir tcp:5555::21"

Once booted in the qemu image, you will want to tar up your modules and place them in a location that an ftp user can access (/var/ftp)

    root@example_microzed:/var/ftp# cd /lib/modules/
    root@example_microzed:/lib/modules# tar czvf modules.tar.gz 3.17.0-xilinx/
    ....
    ....
    root@example_microzed:/lib/modules# mv modules.tar.gz /var/ftp/

Next, on your host pc, connect to this ftp server (log in as 'root'), and pull down the binary. Here is an example of me doing this:

    ctisl@ubuntu:~$ ftp localhost 5555
    Connected to localhost.
    220 Operation successful
    Name (localhost:ctisl): root
    230 Operation successful
    Remote system type is UNIX.
    Using binary mode to transfer files.
    ftp> get modules.tar.gz
    local: modules.tar.gz remote: modules.tar.gz
    200 Operation successful
    150 Opening BINARY connection for modules.tar.gz (285483 bytes)
    226 Operation successful
    285483 bytes received in 0.06 secs (4762.3 kB/s)
    ftp> quit
    221 Operation successful
    ctisl@ubuntu:~$ 

You now have a tarball of your modules. take that modules.tar.gz file and place it in your SD card rootfs under /lib/modules, and untar it with:

    # tar xzvf modules.tar.gz

You should now have a new directory /lib/modules/3.17.0-xilinx/.

Try booting your SD card image with these modules and see if that helps. You may need to run the command depmod -a the very first time you boot with the modules installed, and then reboot. After that, your modules should be integrated into your rootfs.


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