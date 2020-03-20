Building the Zedboard without sudo access

**DISCLAIMER:** These are probably not the most optimal steps you can take to build the box, but these steps did get the box up and running for me. You will also need a Windows host machine for one of the commands (in step 5), unless you can find a Mac alternative.

If anything is unclear, create an issue and tag me (pdrum3) and I'll clarify.

The purpose of this tutorial is to be able to build the Zedboard if you don't have sudo access on the configlab machine at GTRI or configlab2 in the VIP room. If you can get sudo access on one of these machines, then it would be much easier to just follow the steps [here](https://github.gatech.edu/llerner3/vip/wiki/Building-Box-SW-Instructions). As these are what I used to create this tutorial in the first place (with some modifications to make it work without sudo). You will need configlab2, but you won't need sudo, just a regular account.

1. Get the VIP virtual machine and VirtualBox, which will be able to start the virtual machine file. Instructions for that are here (https://github.gatech.edu/llerner3/vip/wiki/getting_started_vm). Make sure that if you're trying to move the VM somewhere (for example from a linux VM where you ssh'd into configlab to get the VM to your host machine where you have VirtualBox installed) that is isn't locked (to unlock a file use chown)

2. Once the virtual machine is up and running, its time to pull the git repository into the VM. Do this as you usually would (make sure you create an SSH key for the virtual machine). Also make sure the SSH key is in the default directory, or it won't work.

3. Once you have the repo, you need to source Petalinux and Vivado in the bashrc file. This makes it so every time the terminal is started, it is able to link to the server which has the license, which allows you to use tools in Vivado that are necessary for the build process. To do this, first open the bashrc file using

sudo nano ~./bashrc

Then copy and paste this at the bottom (The file should have a lot of stuff already there, if you don't see anything you're in the wrong place):

     export XILINXD_LICENSE_FILE='2100@configlab.vip.gatech.edu'
     export LM_LICENSE_FILE='2100@configlab.vip.gatech.edu'
     source /opt/Xilinx/Vivado/2015.4/settings64.sh
     source /opt/Xilinx/petalinux-v2015.4-final/settings.sh\

     alias sudo="sudo env PATH=$PATH"

(this is taken from here https://github.gatech.edu/llerner3/vip/wiki/Shell-Scripts#using-the-build-script)

4. Now that the license is sourced, close and open the terminal. To see if the sourcing worked, you'll see the following message at the top of the terminal:



    PetaLinux environment set to '/opt/Xilinx/petalinux-v2015.4-final'

    INFO: Checking free disk space

    INFO: Checking installed tools

    INFO: Checking installed development libraries

    INFO: Checking network and other services

    WARNING: No tftp server found - please refer to "PetaLinux SDK Installation Guide" for its impact and solution



If you don't see this message, then you'll still be able to continue with the first part of the build process but you'll need to switch to configlab2 for the second part (which I had to do anyways since the licensing was broken on my VM).

---

Now for the tricky part: getting the VM to recognize your SD card. The computer I did this process on had an SD card slot, so the process may be slightly different if you're connecting it using a USB dongle, but it shouldn't be too different. Also, I did this on a Windows host so I don't know how it would be done on OSX, but a good start would be looking how to generate a .vmdk file from VirtualBox.

5. Before beginning this process, completely format the SD card you are using. If it has some correct paritions **do not be tempted to use it, since it will lead to the VM crashing a lot** (it will probably crash for you anyways at least a little). **Also make sure the VM is closed.**

6. Open the Command Prompt as Administrator (this is important for the next command). Type the following command:

wmic diskdrive list brief

You'll get a list of devices that looks something like this:


    Caption           DeviceID            Model             Partitions  Size

    LITEON CV3-CE256  \\.\PHYSICALDRIVE0  LITEON CV3-CE256  3           256052966400

    SDHC Card         \\.\PHYSICALDRIVE1  SDHC Card         2           3972810240

Look for something that looks like an SD card. Here its located at \\\\.\PHYSICALDRIVE1, but it could be different. Also, don't worry about the amount of partitions yet. Next, type the following command to create a file that can be used to link the connection into the VM (make sure you've created the "Hard Disks" folder in the "C:" drive or this command won't work. Also make sure you use the same "PHYSICALDRIVE" that the past command says has the SD card):

"C:\Program Files\Oracle\VirtualBox\VBoxManage" internalcommands createrawvmdk -filename "c:/Hard Disks/sdcard.vmdk" -rawdisk "\\\\.\PHYSICALDRIVE1"

This will create a file named sdcard.vmdk in the Hard Disks directory.

7. In order to use this in your virtual machine now open VirtualBox as Administrator (this is important and you will need to open it as administrator every time from here on out or it will not be able to find your SD card). Go to the virtual machine's settings and go to the "Storage" tab. Choose the green chip looking object at the bottom and choose "add USB controller". Now you will have a new controller in the menu that looks like a USB drive. Click the option next to it to add a hard disk and add your vmdk file by using "choose existing disk".
These instructions were taken from here (http://rizwanansari.net/access-sd-card-on-linux-from-windows-using-virtualbox/) so if you're having any problems I recommend going there to look for clarification.

8. Turn on the VM, and open gparted (if its not installed, install it), and use gparted to format the SD card. This is the part that caused the most crashes for me, so if the VM crashes, just try and VirtualBox as an Administrator again and try the gparted operations again. If it keeps crashing, reformat the SD card and make it so all the space is "unallocated" in Windows "Disk Management" and try again. The instructions for how to format the SD card are here (https://github.gatech.edu/llerner3/vip/wiki/Basic-Board-SD-Boot-Setup). Make sure you get the correct file types and sizes, or when you go to build the root filesystem you will crash the VM.

9. Once everything is formatted correctly, you will for the most part follow the steps here (https://github.gatech.edu/llerner3/vip/wiki/Building-Box-SW-Instructions) with some slight modifications. Follow steps 2 and 3 from this link.

10. Once the root file system is on the SD card, you have got past the part that requires sudo access, and now can switch over to configlab2 for the rest of the steps! I recommend doing this because VirtualBox has a tendency to crash and at the time of writing this the license (that we sourced in step 3) has some issues so the second build script won't work in VirtualBox. If this ever changes though, it would probably be more convenient to just do it from VirtualBox.

11. Power down the VM and remove the SD card, putting it into the Zedboard, and head back over here (https://github.gatech.edu/llerner3/vip/wiki/Building-Box-SW-Instructions) for the rest of the steps (steps 4 onward).