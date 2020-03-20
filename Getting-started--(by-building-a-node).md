### Mesh ###
### of ###
### Objects ###
### Campus ###
### Array ###
### Node ###
 

After reading this document, you should have the tools to build a developable or deployable board.

# Using Linux #


If you're new to Linux, it may benefit you to do some research and either dual boot your computer or set up a virtual machine with Ubuntu. This is the same OS the project is currently working off of. This is not completely necessary, but it will make your work in this class much more convenient for you. In addition to your own  computer, the class has a computer called configlab. You should get a username for this soon if you haven't already.


Here is where you can [Download Ubuntu](http://www.ubuntu.com/download).

[This](https://help.ubuntu.com/community/WindowsDualBoot) is a guide to getting a dual boot going.

This is a guide to get you going on [Installing a VM](http://www.gtrirobolab.gtri.gatech.edu/index.php/installing-linux-in-a-virtual-machine/).

# Using git #

The first step to start developing is to get a copy of the VIP folder. But, to do that you must have an SSH key set up on your git account and computer:

1.	Create an SSH key on your computer for git. Open your terminal and type: “ssh-keygen -t rsa -b 4096 -C "<your_gatech_email@gatech.edu>"

2.	When prompted with “Enter a file in which to save the key” press enter for the default file location

3.	Copy the SSL key to your clipboard with “$ clip < ~/.ssh/id_rsa.pub”.

4.	Log into github and click on your profile (top right). Click settings then in the sidebar click “SSH and GPG”. 

5.	Next, click “New SSH Key”. Paste your key into the key box and type a descriptive name for the title.


The VIP folder is where we will save and share all of our files. First go to [this repo](https://github.gatech.edu/llerner3/vip) then copy the SSH address (which will look something like this: git@github.gatech.edu:llerner3/vip.git) onto your clipboard. Next, go into the terminal and cd into the folder you would want to store everything. After, type “git clone” and paste the SSH link you copied earlier. 
The typical flow of git is as follows (note: you must be in the VIP folder for these commands to work):

1.	Git status

2.	Git add <file you want to add> or Git rm <file you want to remove>

3.	Git commit -m “a small line about what you just did”

4.	Git push

# Format the SD card #

The next step would be to configure the SD card to load on the zedboard. Information on this can be found at this [link](https://github.gatech.edu/llerner3/vip/wiki/Basic-Board-SD-Boot-Setup#sd-card-setup ).

After configuring your SD card, you now want to put the BOOT packages onto your SD card. For this part of the build you should be on a computer with petalinux installed. Either use configlab (class computer) or install petalinux using [these instructions](https://github.gatech.edu/llerner3/vip/wiki/General-Design-Setup-Instructions#installing-petalinux). Cd into vip/fpga/build and run “./build.sh” (if that doesn’t run, execute the command “sudo chmod a+rwx build.sh” first). After running, a new folder should show up with BOOT.bin and image.ub in it. Copy these two files over to the side of your SD card named BOOT.

To build the root fs, cd to the folder vip/fpga/sw and run the command “./build_rootfs.sh –t=path to rootfs on sd card”. Note that this step will ask for a password to use for the default user "ubuntu". Pick something easy to type in, because you will enter it a lot. You can always change to something harder later (and you will when you run the deployment script.)

# Physical Setup #

Make sure the board is set up correctly by going through [this document](https://github.gatech.edu/llerner3/vip/wiki/Basic-Board-SD-Boot-Setup#board-setup)

The final step before turning the machine on is to connect all of the external sensors, microcontrollers, ADCs etc. To do that, follow these tutorials:

[Power/Arduino](https://github.gatech.edu/llerner3/vip/wiki/%5Bv1.0%5D-Power-Circuit-and-Arduino-Controls)

[I2C Sensors](https://github.gatech.edu/llerner3/vip/wiki/%5Bv1.0%5D-I2C-Sensors)

Connect the SYBA audio card to the USB hub and plug the microphone into the mic input.

Connect the USB camera to the USB hub.

Connect the wifi dongle to the USB hub

# Communication #

Communication with the Zedboard on the development level is through serial. [PuTTY](http://www.chiark.greenend.org.uk/~sgtatham/putty/) is a helpful application for doing this. If using windows, plug the Zedboard in using USB and turn the device on. Open the Device manager to see which serial port you have connected. Once this is known, open PuTTY. Type the port into the serial line text box and "115200" into the speed box. After this information has been entered connect. The username will be ubuntu while the password will be something you chose earlier when building the rootfs.

# Deployment Software #

1. programming QSPI: follow [this](https://github.gatech.edu/llerner3/vip/wiki/%5Bv1.1%5D-Firmware-Updates#how-to-prepare-boards) guide steps 1-3.

2. get the latest version of software by following these steps:

>cd /etc/software_updates

>wget http://techcities.vip.gatech.edu/files/new_softwareupdate.secure

>wget http://techcities.vip.gatech.edu/files/new_softwareupdate.sha256

3. make sure everything is running by running /mnt/ramdisk/apps/ev/threaddedpoll.py

4. set up the cron jobs by going to the /etc/cron.d/ folder and commenting out the lines including "ramdisk"

5. reboot, log into mongodb and check for a new identity values

# Checking Node Communication #

To check if the node is sending data, follow these steps or just pave your own way million ways to skin the cat:

1. ssh **your user name here**@techcities.vip.gatech.edu

2. cd ../mongodb

3. sudo ./start_mongo_logged_in_as_python_ssl_server.sh

4. show collections #make sure you are using the right collection

5. use incoming_sensor_data #or the current collection (see step 4)

6. db.incoming_sensor_data.find().limit(10).sort({$natural:-1}) #return latest 10 entries