## Installing Petalinux 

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

## Working with Petalinux

The first step is to source petalinux

     source /opt/pkg/settings.sh

## SD Card Setup

[See Basic Board Boot Setup](Basic-Board-SD-Boot-Setup#sd-card-setup)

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

