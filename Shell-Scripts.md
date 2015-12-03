Shell scripts to speed up various tasks. 

To edit file  in order to change file parameters do the following.

    sudo gedit <filename>

## Table of Contents
1. [Github](Shell-Scripts#github)
2. [Chroot](Shell-Scripts#chroot)
3. [Installing Petalinux](Shell-Scripts#installing-petalinux)

## Github ##

Here are the typical commands you need to add a file to the git repository

If it is your first time:

    sudo git config http.sslVerify false

Or

    export GIT_SSL_NO_VERIFY=1

then

    git clone https://github.gatech.edu/llerner3/vip.wiki

To add a weekly presentation navigate to vip.wiki folder

    git pull

Manually add the file you want to change into the correct folder (format is week_<#>_general_design.ppt) and then:

    git add .
    git commit -m "<your message>"
    git push

## Chroot ##

    #If this is your first time chrooting install the following
    sudo apt-get install qemu-user-static

Then run the following:

    #!/bin/bash
    #chroot into your arm device
    #change first line as per your machine
    
    cd /media/<add your username>/rootfs
    sudo cp /usr/bin/qemu-arm-static usr/bin/
    sudo mv etc/resolv.conf etc/resolv.conf.saved
    sudo cp /etc/resolv.conf etc/resolv.conf
    for m in `echo 'sys dev proc'`; do sudo mount /$m ./$m -o bind; done
    sudo LC_ALL=C chroot . /bin/bash

To get out of chroot:

    for m in `echo 'sys dev proc'`; do sudo umount ./$m; done
    mv etc/resolv.conf.saved etc/resolv.conf

## Installing Petalinux ##

Download Petalinux 2014.4 .run file:

http://www.xilinx.com/support/download/index.html/content/xilinx/en/downloadNav/embedded-design-tools/2014-4.html


    #!/bin/bash
    #Install libraries
    #Make new directory and install
    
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
    sudo apt-get install minicom
    
    mkdir /opt/pkg
    ./petalinux-v2014.4-final-installer.run /opt/pkg
