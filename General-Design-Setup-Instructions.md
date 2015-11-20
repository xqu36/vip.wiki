Current working standard OS: [gen-des-ubuntu-v1.0](https://github.gatech.edu/llerner3/vip/tree/master/gen-des-ubuntu-v1.0) details

## Table of Contents ##

1. [Software Setup](General-Design-Setup-Instructions#table-of-contents)
 2. [Installing Petalinux](General-Design-Setup-Instructions#installing-petalinux)
 3. [Petalinux Project Creation](General-Design-Setup-Instructions#petalinux-project-creation)
   4. [Custom Kernel](General-Design-Setup-Instructions#custom-kernel)
    5. [Custom Rootfs](General-Design-Setup-Instructions#custom-rootfs)
     6. [Configuring Projects](General-Design-Setup-Instructions#configuring-projects)
      7. [Device Tree](General-Design-Setup-Instructions#device-tree)

2. [Hardware Setup](General-Design-Setup-Instructions#device-tree)
 3. [SD Card Setup](Basic-Board-SD-Boot-Setup#sd-card-setup)
  4. [Adding Modules via FTP](General-Design-Setup-Instructions#adding-modules-via-ftp)
   5. [Custom Rootfs](General-Design-Setup-Instructions#custom-rootfs)



## Installing Petalinux ##

Get Tar file for petalinux 2014.4 here:

http://www.xilinx.com/support/download/index.html/content/xilinx/en/downloadNav/embedded-design-tools/2014-4.html

Installing petalinux requires copious amounts of libraries. If you are working in Ubuntu these will be the commands:

    sudo apt-get install tofrodos
    sudo apt-get install iproute
    sudo apt-get install gawk
    sudo apt-get install gcc
    sudo apt-get install git-core
    sudo apt-get install make
    sudo apt-get install net-tools
    sudo apt-get install ncurses-dev
    sudo apt-get install libncurses5-dev
    sudo apt-get install tftpd
    sudo apt-get install zlib1g-dev
    sudo apt-get install flex
    sudo apt-get install bison
    sudo apt-get install setup 32but libs
    sudo apt-get install support in ubuntu
    sudo apt-get install lib32z1
    sudo apt-get install lib32ncurses5
    sudo apt-get install lib32bz2-1.0
    sudo apt-get install ia32gcc1
    sudo apt-get install lib32stdc++6
    sudo apt-get install libselinux1
    
To standardize file paths across team member computers and to make writing shell scripts easier, make this path and extract the petalinux installer there.

    mkdir /opt/pkg
    ./petalinux-v2014.4-final-installer.run /opt/pkg

## Petalinux Project Creation ##

The first step is to source petalinux

     source /opt/pkg/settings.sh

## SD Card Setup ##

[See Basic Board Boot Setup](Basic-Board-SD-Boot-Setup#sd-card-setup)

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

##Building a Kernel using Petalinux Tools

## Ethernet Setup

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