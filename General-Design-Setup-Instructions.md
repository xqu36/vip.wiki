
**ROOTFS BUILD INFORMATION AS OF 3/31/2016:**

In order to run an up-to-date version of the rootfs for deployment with v1.0, start by downloading the file listed below, and then following the instructions starting at [Hardware Setup](General-Design-Setup-Instructions#sd-card-setup). A quick check list for implementing the design.

1. Format SD Card.

2. Copy the Image.ub and BOOT.bin files created from the build script to the BOOT partition of the SD Card.

3. Unpack the ubuntu core rootfs onto the rootfs partition of the SD card.

4. Edit/Create the .conf files in order for the rootfs to be bootable on the zedboard.

5. Chroot into the rootfs and setup the ubuntu/root user, adding them into the SU groups.

6. Copy over the /fpga/sw/apps/modules folder from the cloned er88/vip git to the /lib/modules folder on the SD card. The modules folder may need to be created if not already on the device.

7. While still in chroot, apt-get update, and download and install the listed packages.

8. If on first boot the clock sync error persists, follow the instructions in the FAQ down below.

Optional: To copy over any files to the rootfs, access the SD card through a personal, or lab computer and copy the files over into the usr/bin, or /lib folders to be accessible once the SD card is used to boot the zedboard.


Ubuntu rootfs tar: [ubuntu-core-14.04.3-core-armhf](http://cdimage.ubuntu.com/ubuntu-core/releases/14.04.3/release/ubuntu-core-14.04.3-core-armhf.tar.gz) Download and then follow instructions in the Booting with Non Xilinx rootfs section.
ANY SD CARD PREPARED BY GD-I HAS THE LOGIN INFORMATION ubuntu:root

## Table of Contents ##

1. [Software Setup](General-Design-Setup-Instructions#table-of-contents)
 2. [Installing Petalinux](General-Design-Setup-Instructions#installing-petalinux)
 3. [Petalinux Project Creation](General-Design-Setup-Instructions#petalinux-project-creation)
   4. [Non Xilinx Kernel Options and Setup](General-Design-Setup-Instructions#non-xilinx-kernel)
    5. [Non Xilinx Rootfs Options](General-Design-Setup-Instructions#non-xilinx-rootfs)
     6. [Configuring Projects](General-Design-Setup-Instructions#configuring-projects)
      7. [Configuring Device Tree](General-Design-Setup-Instructions#configuring-device-tree)

2. [Hardware Setup](General-Design-Setup-Instructions#sd-card-setup)
 3. [SD Card Setup](Basic-Board-SD-Boot-Setup#sd-card-setup)
 4. [Booting with a Non Xilinx Rootfs](General-Design-Setup-Instructions#booting-with-non-xilinx-rootfs)
   5. [Chrooting](General-Design-Setup-Instructions#chrooting)
    6. [Adding Modules via FTP](General-Design-Setup-Instructions#adding-modules-via-ftp)

3. [Interacting With the Board](General-Design-Setup-Instructions#interacting-with-the-board)
 4. [Using Latest General Design Build](General-Design-Setup-Instructions#running-gen-des-ubuntu-rootfs)
   5. [Download and Unpackage](General-Design-Setup-Instructions#download-and-unpackage)
    6. [Connecting to a Network](General-Design-Setup-Instructions#using-dhcp)

4. [Xilinx AXI Streaming FIFO Device Driver Development](General-Design-Setup-Instructions#xilinx-axi-streaming-fifo-device-driver-development)
 5. [Linux Character Device Driver Basics](General-Design-Setup-Instructions#linux-character-device-driver-basics)
 6. [Understand AXI FIFO User Manual](General-Design-Setup-Instructions#understand-axi-fifo-user-manual)
 7. [AXI FIFO Driver Testing](General-Design-Setup-Instructions#axi-fifo-driver-testing)
 8. [General Reference](General-Design-Setup-Instructions#general-reference)

5. [Issues and FAQ](General-Design-Setup-Instructions#issues-and-faq)
 
## GETTING STARTED ##

To get started working on this project you will neeed to have a version of linux running on your machine. You can either have a linux partition or install a VM. They both have their advantages, but it seems that having a linux partition is the better solution.

Here is where you can [Download Ubuntu](http://www.ubuntu.com/download).

[This](https://help.ubuntu.com/community/WindowsDualBoot) is a guide to getting a dual boot going.

This is a guide to get you going on [Installing a VM](http://www.gtrirobolab.gtri.gatech.edu/index.php/installing-linux-in-a-virtual-machine/).

![flowchart](images/general_design/projectcreationchart.png "Flowchart")

## INSTALLING PETALINUX ##

Get .run file for petalinux 2014.4 [here](http://www.xilinx.com/support/download/index.html/content/xilinx/en/downloadNav/embedded-design-tools/2014-4.html).

Installing petalinux requires copious amounts of libraries. If you are working in Ubuntu [**these**](Shell-Scripts#installing-petalinux) will be the commands.
    
To standardize file paths across team member computers and to make writing shell scripts easier, make this path and extract the petalinux installer there.

    mkdir /opt/pkg
    ./petalinux-v2014.4-final-installer.run /opt/pkg

## PETALINUX PROJECT CREATION ##

The first step is to source petalinux

     source /opt/pkg/settings.sh

After sourcing the settings file, the petalinux commands can be used to create a project.

     petalinux-create --type project --template zynq --name <project.name>

This will create the folder structure for the petalinux project under the name given. The template option can be used to setup a project based on the zynq family of boards. Once the project has been established, change to the project directory and import the hardware description file to begin configuring the system.

     petalinux-config --get-hw-description=</path/location/>

The location should be to the folder in which the .hdf file is stored and not to the .hdf itself. Once the hardware file has been imported, the user will be placed into the basic petalinux configuration window. The configuration options are numerous and not covered in this general setup guide, for more details regarding the configuration options, including how to setup to boot from an SD card, see [Configuring Projects](General-Design-Setup-Instructions#configuring-projects). To build the kernel after the configuration is complete use the petalinux-build command.
     
     petalinux-build

The folders build, and images will now be available in the project folder. At this point if there are changes that need to be made to the device tree, follow the [Configuring Device Tree](General-Design-Setup-Instructions#configuring-device-tree) steps. To boot from an SD card, bootable files will need to be created using the package command. Change directory into the <petalinux project>/images/linux/ directory and run the package command.

    petalinux-package --boot --fpga <bitstream file> --fsbl <fsbl file> --u-boot

Four options, and two files are needed for the package command. --boot and --u-boot are petalinux arguments which will not need a file attached, but tell the program to to crate bootable files using the u-boot system. The --fpga requires the path to the bitstream file(.bit) exported from the Vivado software package. A first stage boot loader(.elf) is also required to complete the package command. The petalinux-build command should have created a default zynq_fsbl.elf file in the images directory which can be used to finalize the package. However, for more advanced builds which have a custom fsbl, the path should be addressed here. 

Once the package is complete, the BOOT.BIN and Image.ub files will  be placed into the <project>/images/linux/ directory, and can be copied to the SD card to boot.

### Non Xilinx Kernel ###

Changing the kernel away from Xilinx has limited appeal, as it will most likely take a lot of work to get it working correctly with the board. However, we did attempt to change the kernel once or twice. The two systems we used that worked:

Xilinx: The Xilinx kernel is used by default when building packages using petalinux. The base design is from kernel.org, but has been altered specifically on the Zynq boards with the available template. The Xilinx comes with a more in depth BSP and Device Tree generated for the Zynq products, and includes an extensive list of drivers pre-installed in the system. (wiki.xilinx.com/Linux+Drivers). No additional setup after installing petalinux is required to begin using the Xilinx kernel, however the same procedures can be followed in order to use a newer version.

[Linaro](https://www.linaro.org/downloads/): Worked when attempted, but there is little appeal in changing as it does not have the same level of support that the base Xilinx kernel does.

[Xillybus](http://xillybus.com/download): This is the first thing we tried after the version that ships with the board. It describes itself as "A full Linux distribution, including the Xillybus IP core and drivers, for running a complete graphical desktop in the platform". The issue is the high licensing cost at $10,000 a node.


To use a non-xilinx kernel, or to use an updated version, first download the desired kernel. Create a new directory, <petalinux project>/components/linux-kernel/<kernel version>, and unpackage the downloaded kernel into that directory. If the downloaded file was a .tar file, use some version of:

    tar -xzvf modules.tar.gz <project path>

After creating the directory and loading your kernel files, open the configuration window.

    petalinux-config

![petalinux-config](images/general_design/petalinux-config-screen.png "Configuration Screen")
![petalinux-config](images/general_design/petalinux-config-linux-system.png "Linux System")
![petalinux-config](images/general_design/petalinux-config-kernel-choice.png "Kernel Choice")

Navigate to 'Linux Components Selection -> Kernel ->' and select the kernel version that you want to use. Exit and save from the configuration tool. In order to use the new kernel, the project will have to be rebuilt and packaged following [Petalinux Project Creation](General-Design-Setup-Instructions#petalinux-project-creation) steps.

### Non Xilinx rootfs ###

We have tried several non-xilinx rootfs. These are some of the pros and cons of each of the ones we have tried:

[Linaro](http://www.linaro.org/): This is a well respected rootfs that is already made to work on our device and built to run on mobile android devices. It is open source and free, but came with a few issues, including difficulty using the opkg management suite. The main reason the general design team decided against it, is because most are familiar with a ubuntu linux distribution. There were no tangible benefits for the added confusion.

[Ubuntu](https://developer.ubuntu.com/en/snappy/start/): This is the distribution that we are currently working with due to ease of use and many people's familiarity with it. Offers almost full support through package management suite apt, and has good documentation for use on the Zynq products.

[Xillybus](http://xillybus.com/download): This is the first thing we tried after the version that ships with the board. It describes itself as "A full Linux distribution, including the Xillybus IP core and drivers, for running a complete graphical desktop in the platform". The issue is the high licensing cost at $10,000 a node.

Other Possible Options (none of these have been tested):

[Arch Linux](http://archlinuxarm.org/)

[Debian](https://wiki.debian.org/ArmHardFloatPort)

[Fedora](http://fedoraproject.org/wiki/Architectures/ARM)


### Configuring Projects ###

The petalinux-config tools has many additional options which can be used to alter the base kernel, or rootfs of the xilinx system. In general when using a non-xilinx rootfs, the default rootfs changes will not effect the bootable software, however if needed the rootfs can be configured using the command:

    petalinux-config -c rootfs

It is helpful to open the rootfs config interface to be able to see what modules are available on the base design, or if the base system is ever needed with additional functionality. Additional kernel settings can be accessed using a similar command:

    petalinux-config -c kernel

To change the boot type from Initramfs to a SD card or other boot type, navigate to the petalinux project folder and enter the general config setup:
  
    petalinux-config

Now choose navigate to 'Image Packaging Configuration -> Root Filesystem Type ->' and choose SD Card. Exit and save the configuration changes, then complete the setup following the steps at [Petalinux Project Creation](General-Design-Setup-Instructions#petalinux-project-creation). **While initramfs will not save any changes made to the rootfs, and will default back to the original build once powered off, the SD card boot will save all changes made.**

### Configuring Device Tree ###

Adding Ethernet Port as an Example Device Tree Edit:
Before the ethernet port can be used on the ZedBoard the default device tree must be edited to add the phy0 device. When working in a petalinux project, the .dts file can be found under the directory '/subsystems/linux/configs/device-tree/'. **You must add the new entry into the system-top.dts file. All other .dts files will revert back to their default state when building the linux kernel.** Add the following to the system-top.dts file:


    &gem0 {
    phy-handle = <&phy0>;
    phy-mode="rgmii-id";
    ps7_ethernet_0_mdio: mdio {
    phy0: phy@0 {
    compatible = "marvell,88e1510";
    device_type = "ethernet-phy";
    reg = <0>;
    };
    };
    };

Once the device tree is up-to-date, rebuild the kernel using the petalinux-build command, and repackage the BOOT.bin and Image.ub files if necessary.

## SD CARD SETUP ##

[See Basic Board Boot Setup](Basic-Board-SD-Boot-Setup#sd-card-setup)

## Booting With Non-Xilinx rootfs ##

**NOTE** If you just want a fresh build, GD-I will be uploading a tar file to the shares drive. Alternatively, you can just get the working BOOT.BIN and image.ub along with the 14.04.03 ubuntu rootfs.

The current working build is posted at the top of this page. However if you want to use a different rootfs here are the steps that you will need to follow. This example is written for the ubuntu core, but there are other options such as linaro.

[Ubuntu Core Releases](http://cdimage.ubuntu.com/ubuntu-core/releases/)

[Linaro Downloads](http://www.linaro.org/downloads/)

To begin follow the proper steps for formatting your SD card outlined [here](Basic-Board-SD-Boot-Setup#sd-card-setup).

Once the card is formatted correctly, place the BOOT.bin and Image.ub files onto the BOOT partition, and extract the the rootfs tar files onto the rootfs partition. The Image.ub and BOOT.bin are obtained using the petalinux suite. For more information see [Petalinux Project Creation](General-Design-Setup-Instructions#petalinux-project-creation).

    sudo tar -C /media/<your name>/rootfs -xzpf <external-rootfs>.tar.gz
 
Now modify /etc/security/access.conf to add the Zynq's UARTs to the allowed list. If this is not completed it is possible that access to the board using the serial port will be unavailable. 

    cd etc/security/
    sudo gedit access.conf

Copy and paste the following at the very bottom of the file:

    # Zynq's UARTs
    ttyPS0
    ttyPS1

Create the file /etc/init/ttyPS0.conf:

    cd ..
    cd init/
    sudo gedit ttyPS0.conf 

Add the following text to the file:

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

Now you will need to add your kernel specific modules to the rootfs. To do this boot into an initramfs (the normal image.ub filesystem. This must be changed in the petalinux project configuration.) and tar up the /lib/modules/<kernel> directory and save it to your system. Alternately, you can search the Petalinux project directory for your modules and install them into the new rootfs at /lib/modules/…

If this process does not work you will need to follow the Adding Modules sub section.

### Chrooting ###

If you are working with Ubuntu Core you will need to add a user and update the package management sources. To chroot do the following:

[Follow this link to chroot](https://github.gatech.edu/llerner3/vip/wiki/Shell-Scripts#chroot).

[Chroot Source](https://askubuntu.com/questions/216621/how-to-add-user-to-separate-filesystem-armel).

Once you are chrooted use the following command to add a user, and add them to the admin and sudo user groups.

    adduser <name>
    addgroup <name> adm
    addgroup <name> sudo

Add additional repositories for apt to use:

    echo "deb http://ports.ubuntu.com/ trusty main restricted universe multiverse" > /etc/apt/sources.list
    echo "deb http://ports.ubuntu.com/ trusty-security main restricted universe multiverse" >> /etc/apt/sources.list
    echo "deb http://ports.ubuntu.com/ trusty-updates main restricted universe multiverse" >> /etc/apt/sources.list
    echo "deb http://ports.ubuntu.com/ trusty-backports main restricted universe multiverse" >> /etc/apt/sources.list

If this is the first time you have chrooted into the system run the following commands to update the apt package management software (do this after echoing servers):

    apt-get dist-upgrade
    apt-get update

It is also helpful to add some utility to your rootfs before booting on the board, but the following steps are optional based on your needs.

Some things you might consider adding if you want to use the scripts for the sensors from the raspberry pi (not yet ported to the v1.0 build):

    sudo apt-get install i2c-tools
    sudo apt-get install python-dev
    sudo apt-get install python-pip
    sudo apt-get install ntp
    sudo apt-get install ntp-simple
    sudo apt-get install ssh
    sudo apt-get install etc

If you add pip you will need to install these components aswell:

    sudo pip install Adafruit_Libraries
    sudo pip install python-smbus

### Adding Modules via FTP ###

To package the modules, the base initramfs system will need to be booted through the qemu emulation tool This will run the the build through your system, but will emulate a boot on the zynq board. A port connection will need to be added upon boot in order to allow for the computer to interact to the emulation boot. From the <petalinux project> directory, bind port 21 to some random port, e.g:

    $ petalinux-boot --qemu --kernel --qemu-args "-redir tcp:5555::21"

Once booted in the qemu image, you will want to tar up your modules and place them in a location that an ftp user can access such as /var/ftp.

    root@example_microzed:/var/ftp# cd /lib/modules/
    root@example_microzed:/lib/modules# tar czvf modules.tar.gz 3.17.0-xilinx/
    ....
    ....
    root@example_microzed:/lib/modules# mv modules.tar.gz /var/ftp/

Next, on your host pc, connect to this ftp server (log in as 'root'), and pull down the tar files.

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

    # tar -xzvf modules.tar.gz

You should now have a new directory /lib/modules/3.17.0-xilinx/.

You may need to run the command depmod -a the very first time you boot with the modules installed, and then reboot. After that, your modules should be integrated into your rootfs.


## INTERACTING WITH THE BOARD ##

For the physical Setup of the board go to this link:

[Board Setup](Basic-Board-SD-Boot-Setup#board-setup)

Once you setup the jumpers on the board and connect it to your computer, you are ready to see if everything is working. 

First you will need a program that can talk to the board. Minicom is what we have used, alternately you can use [Screen](Basic-Board-SD-Boot-Setup#serial-communication-setup-linux).

    sudo apt-get install minicom

Once you have installed minicom, and plugged the USB cable from your computer into the UART port of the Zynq board, you will need to determine which port you are using.

    sudo dmesg | grep "tty"

A list of recent activity of your USB ports will appear. Look for the most recent change which should be listed as "ttyUSB0" or "ttyACM0". Now that you know the port that you are working with, run minicom with the -s argument to access the settings.

    sudo minicom -s

If this is your first time you may need to change where minicom looks for the device. Choose the third option, "Serial Port Setup" to access the port settings. Hit 'A' to alter the serial device line, and change the entry to match the port which you are using. Use the 'Enter' key to confirm your changes. All of the other settings should match the following:

![minicomsettings](images/general_design/minicom-settings.png "Minicom -s Settings Scren")    

Now that you have minicom setup correctly. Chose 'Exit', which should exit you into minicom accessing the Zynq board through the serial device. If you don't see activity in the terminal indicating a booting device, reset the Zynq board and allow the power to cycle off and on again. Once the device displays a command line, enter the boot command to start booting the device.

    boot

This should now make the board boot from the SD card. It will then prompt you to enter in your credentials. If you are using the base Xilinx build, the username and password should both be 'root'. If you are using a non-Xilinx rootfs, you should have already established login credentials.  

There is a current bug for the Ubuntu core version that we are using that causes a CPU clock frequency error. To solve this you currently have to enter the following:

    sudo update-rc.d ondemand disable

### Running Gen Des Ubuntu rootfs ###

The rest of the information on this page will assume that you have a serial connection with the Zynq board working, the newest version of the general design teams kernel and rootfs setup on a formatted SD card, and have been successful at getting the device to boot. 

## Download and Unpackage ##

Download the most recent distribution of the Gen Des build from the code base at the top of the screen. The latest kernel BOOT.bin and Image.ub should be listed in the linux kernel folder, and the rootfs should be under the rootfs directory as a multu-part tar.gz.0X file. Download all of the split tar files into a directory, and use the following command to recombine the files.

    sudo bash -c 'file1.tar.gz0X file2.tar.gz0X .... >> combined-file.tar.gz'

The first half of the command must include all of the tar.gz0X files listed out one by one to complete the combination. When done, unpackage the recombined tar file using the standard tar commands. Use the x argument to unpackage, and the z argument to decompress.

    tar -xzvf combined-file.tar.gz

The file can be unpackaged into the rootfs directory of the SD card that will be used to boot, or the files will need to be moved after being decompressed. Once the boot files and rootfs files are in place, connect to the UART port of the board, place the SD card into the SD port, and turn the Zynq board on. When prompted with a command line enter the command boot to load the kernel.

Once started, there will be a prompt for login information which should be provided in the readme file of the latest build. Most commonly used is ubuntu:root. 

## Using DHCP ##

Once successfully booted and the cable connected to the ethernet port, the dhclient can be run to grab a DHCP ip address. First the ethernet device being used will need to be determined. By default, it should be eth0 but it is possible that the device will show up as something else. Run a list command on the network devices directory to see which ports are active.

    ls /sys/class/net

This should produce a list of devices on the board. Take note of the eth device, as it will need to be set to down status using the ip commands.

    sudo ip link set dev eth0 down

Using the dhclient command, the device will be reverted back to an up status after grabbing an ip address for the DHCP compatible network.

    sudo dhclient eth0

Network access should now be available using the ubuntu v1.0 build.

The script used for the cron job is

    #1/bin/bash
    sudo ip link set dev eth0 down
    sudo dhclient eth0

## I2C Tools and Sensor Scripts ##

Currently being resolved.



## Xilinx AXI Streaming FIFO Device Driver Development ##
 (Reference: Research Linux Kernel Driver Implementation for AXI Streaming FIFO # 73)

### Linux Character Device Driver Basics ###

The canonical resource for Linux Kernel Driver development is the LDD3 book. Although this resource is targeted to the Linux 2.6 kernel, it is still highly relevant to our Linux 4.0 kernel in Petalinux 2015.4. There may be a few changes to implementation details, however the spirit and general structure remains the same. This specific chapter from LDD3 will tell you about the basic components in a character device driver:

https://lwn.net/Kernel/LDD3/


####As an exercise:####

http://derekmolloy.ie/writing-a-linux-kernel-module-part-1-introduction/

http://derekmolloy.ie/writing-a-linux-kernel-module-part-2-a-character-device/

Here is a slide deck given during Xilinx Training specifically for Linux Device Driver development. It specifically discusses Driver Development within Petalinux (which is the Operating System we are using). It also discusses character device files which is the type of driver we will want to implement.

####Please access this resource here:####

https://forums.xilinx.com/xlnx/attachments/xlnx/ELINUX/11786/2/drivers-sessions1-2-public.pdf


### Understand AXI FIFO User Manual ###

http://www.xilinx.com/support/documentation/ip_documentation/axi_fifo_mm_s/v4_1/pg080-axi-fifo-mm-s.pdf


####How to understand the user manual?####

1. Understand the Design Flow

It’s important for you to understand the general design flow before developing the driver. The entire design flow is specified in the "Programming Sequence" section, starting on page 36 in the user manual. It's provided as pseudo code that goes through "Power-up", "Transmit a Packet" and "Receive a Packet". The pseudo code looks at FIFO functionalities from a high-level and can then be implemented by the functions written to access low-level addresses in the FIFO module. 

2. Understand the Register Space

A list of register names and descriptions are listed in "Register Space" section, on page 20 of the user manual. Each register is 32 bit long and each bit serves different functionalities. Individual register's bit definition and access right are defined and explained on the following pages.

### AXI FIFO Driver Testing ###



### General Reference ###

Product documentation for AXI Steaming FIFO:

http://www.xilinx.com/support/documentation/ip_documentation/axi_fifo_mm_s/v4_1/pg080-axi-fifo-mm-s.pdf

More Linux Device Driver resources:

http://free-electrons.com/doc/training/linux-kernel/linux-kernel-slides.pdf

http://derekmolloy.ie/writing-a-linux-kernel-module-part-1-introduction/

http://derekmolloy.ie/writing-a-linux-kernel-module-part-2-a-character-device/

## ISSUES AND FAQ ##

### CPU Freq Error Using Ubuntu ###

![cpufrequency](images/general_design/cpufreqerr.png "CPU Frequency Error")

There is a current bug for the Ubuntu core version that we are using that causes a CPU clock frequency error. To solve this you currently have to enter the following:

    sudo update-rc.d ondemand disable

### INVALID MAGIC ###

![themagiczarerealz](images/general_design/invalidmagic.png "Linux Runs on Magic.")

Your flux capacitor has drained to a recent electrical storm, and your laptop must be placed in the magnetron on Van Leer 6th floor.