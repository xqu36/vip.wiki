Shell scripts to speed up various tasks. 

To edit file  in order to change file parameters do the following.

    sudo gedit <filename>

You will have to add this to the top of any file that you want to turn into a script:

    #!/bin/bash

Otherwise, you can just copy and paste the entire command list into your terminal and it should run sequentially.

## Table of Contents

1. [Key Generation](Shell-Scripts#key-generation)
2. [Github](Shell-Scripts#github)
3. [Chroot](Shell-Scripts#chroot)
4. [Installing Petalinux](Shell-Scripts#installing-petalinux)
5. [Using the Build Script](Shell-Scripts#using-the-build-script)
6. [Minicom Examples](Shell-Scripts#minicom-examples)

## Key Generation ##

    #! /bin/bash
    printf 'Device xc7z020;\nKey 0 ' >> zedboard_key.nky
    aes_key="$(openssl enc -aes-256-cbc-hmac-sha1 -k secret -P)"
    printf "${aes_key:26:64}" >> zedboard_key.nky
    printf ';\nKey StartCBC ' >> zedboard_key.nky
    printf "${aes_key:95:32}" >> zedboard_key.nky
    printf ';\nKey HMAC ' >> zedboard_key.nky
    hmac_key="$(openssl enc -aes-256-cbc-hmac-sha1 -k secret -P)"
    printf "${hmac_key:26:64}" >> zedboard_key.nky
    printf ';' >> zedboard_key.nky

This script does not work with certain installations of OpenSSL. For example, given two computers running Ubuntu Linux both with OpenSSL version 1.01f installed will not both recognize the command ```openssl enc -aes-256-cbc-hmac-sha1 -k secret -P``` because of the ```-aes-256-cbc-hmac-sha1``` argument.

## Github ##

Here are the typical commands you need to add a file to the git repository

If it is your first time:

Follow [this](https://help.github.com/articles/generating-a-new-ssh-key-and-adding-it-to-the-ssh-agent/) to get your SSH key generated.

After generation of your ssh key, go to your .ssh folder and output the contents of your ssh public key. Manually copy and paste it into your user profile.

    cd .ssh
    cat id_ras.pub

Follow [this](https://help.github.com/articles/setting-your-email-in-git/) to set up your global username and email.

then

    git clone git@github.gatech.edu:llerner3/vip.git
    git clone git@github.gatech.edu:llerner3/vip.wiki

To add a weekly presentation navigate to vip.wiki folder

    git pull

Manually add the file you want to change into the correct folder (format is week_<#>_general_design.ppt) and then:

    git add <file name> 
    git commit -m "<your message>"
    git push

To checkout a branch

    git checkout <branch>

## Chroot ##

    #If this is your first time chrooting install the following
    sudo apt-get install qemu-user-static

Then run the following:

    #chroot into your arm device
    #change first line as per your machine

    cd /media/<add your username>/rootfs
    sudo cp /usr/bin/qemu-arm-static usr/bin/
    sudo mv etc/resolv.conf etc/resolv.conf.saved
    sudo cp /etc/resolv.conf etc/resolv.conf
    for m in `echo 'sys dev proc'`; do sudo mount /$m ./$m -o bind; done
    sudo LC_ALL=C chroot . /bin/bash

To get out of chroot:

    exit
    for m in `echo 'sys dev proc'`; do sudo umount ./$m; done
    sudo mv etc/resolv.conf.saved etc/resolv.conf

## Installing Petalinux ##

Download Petalinux 2014.4 .run file:

http://www.xilinx.com/support/download/index.html/content/xilinx/en/downloadNav/embedded-design-tools/2014-4.html
    
    #Install libraries needed by Petalinux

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

    #This makes standard file path for everyone in the group to use.
    
    mkdir /opt/pkg
    ./petalinux-v2014.4-final-installer.run /opt/pkg

## Using the Build Script 

To use the build script, do the following:

Clone or move to the right folder and pull the repo

     git pull 

Move into the correct spot in the repo
    
     cd vip/fpga/build

Export licenses and source software (locations of sourcing may not be accurate) **[Change Here if this changes](https://github.gatech.edu/llerner3/vip/wiki/getting_started_vivado)**
**Edit your bashrc file - sudo nano ~./bashrc - and include this: **
```bash
     export XILINXD_LICENSE_FILE='2100@configlab.vip.gatech.edu'
     export LM_LICENSE_FILE='2100@configlab.vip.gatech.edu'
     source /opt/Xilinx/Vivado/2015.4/settings64.sh
     source /opt/Xilinx/petalinux-v2015.4-final/settings.sh\

     alias sudo="sudo env PATH=$PATH"
```
Run the build - there are many options to enable check [line 34 here](https://github.gatech.edu/llerner3/vip/blob/master/fpga/build/build.sh)

     ./build.sh -v

If that doesn’t run, execute the command 

    sudo chmod a+rwx build.sh

Then try the build again. After completion there will be a folder called boot which will have your image.ub and BOOT.bin. Copy both of these onto your SD card that you set up [correctly](https://github.gatech.edu/llerner3/vip/wiki/Basic-Board-SD-Boot-Setup). To build the root fs, cd to the folder vip/fpga/sw 

    cd vip/fpga/sw

and run the command 

    ./build_rootfs.sh –t=<path to rootfs on sd card>

Note that this step will ask for a password to use for the default user "ubuntu". 

## Minicom Examples

When using your machine, usually requires sudo to change settings. On configlab can do the following if plugging zedboard into usb.

    minicom -D /dev/ttyACM0

To find all devices (need this to change minicom settings to right spot)

    ls /dev | grep tty 

To find a recently plugged in device

    dmesg | grep tty