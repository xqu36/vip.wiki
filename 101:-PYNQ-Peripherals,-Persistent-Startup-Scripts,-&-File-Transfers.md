
***

# Python Scripting for the PYNQ-Z1 board

***

## Purpose
This wiki is intended to serve as a tutorial for getting acquainted with the following tasks:
*  Accessing the Xilinx Linux kernel with a terminal
*  Manipulating onboard peripherals via the IPython shell and Python command line interpreter
*  Writing and running scripts on the board using Vim
*  Designing startup scripts with persistent polling functions (execute on boot, continuously poll for inputs)
*  File transfer & SSH connectivity between the board and your machine

Prerequisites:
*  Linux OS or VM
*  Internet connection
*  Minicom terminal emulator or equivalent: Screen, Picocom, etc.
*  Vim screen editor or equivalent: Nano, Emacs, etc.
*  Attention span
*  All items in the image below (plus one additional Ethernet cable for the File Transfer section)

***

![](https://allofyourbases.files.wordpress.com/2017/07/img_2036.jpg?w=1206&h=904)

## Connecting to the PYNQ Board with a Terminal
### Board Setup
To gain access to the Xilinx Linux kernel running on your board, first ensure proper configuration:
![ Board Setup ](https://allofyourbases.files.wordpress.com/2017/07/diagram.png)
1. Set the JP4 / Boot jumper to the SD position by placing the jumper over the top two pins of JP4 as shown in the image. (This sets the board to boot from the Micro-SD card)
2. To power the PYNQ-Z1 from the micro USB cable, set the JP5 / Power jumper to the USB position by placing the jumper over the bottom two pins as shown in the image. (You can also power the board from an external 12V power regulator by setting the jumper to REG.)
3. Insert the Micro SD card loaded with the PYNQ-Z1 image into the Micro SD card slot underneath the board.
4. Connect the provided UART/USB cable to your PC/Laptop, and to the PROG - UART / J14 MicroUSB port on the board.
5. Connecting the board to Ethernet is not required for the majority of this tutorial, but will be necessary for the File Transfer section below.
6. Turn on the PYNQ-Z1 by flipping the Power switch.


### Minicom
In your machine's Linux environment (native or virtual), open a Terminal window. We will be using a terminal emulator and serial communication program called Minicom for controlling our board, so if you have an Internet connection and Minicom is not already installed on your machine (can be determined with the command `minicom --version`) then go ahead and do so by executing the command `sudo apt-get install minicom`.

To setup your serial port configuration for Minicom, enter `sudo minicom -s` in your command prompt. A Minicom graphical interface should display a square titled "[configuration]" within your terminal. Use the up and down directional keys on your keyboard to navigate to **Serial port setup** and press enter to select. 

Make the following configuration changes:
*  Type **A** and set **Serial Device** to **/dev/ttyUSB1** 
*  Type **F** to toggle **Hardware Flow Control** to **No** 
*  Ensure that **E - Bps/Par/Bits** is set to **115200 8N1**, then accept these changes by pressing enter
![](https://image.ibb.co/n14gJH/Screen_Shot_2018_02_22_at_8_44_29_PM.png)
*  Next, navigate to **Modem and dialing settings** and set every option (from item **A - Init String** to **I - Connect String**) to nothing so that Minicom does not regard our board as an ordinary modem device; hit enter to accept changes
![](https://image.ibb.co/cO8mkx/Screen_Shot_2018_02_22_at_8_46_21_PM.png)
*  Finally, scroll down to **Save setup as dfl** and hit enter. 

Selecting the **Exit** menu option should return you to the main Minicom window. Press enter once or twice and you should see the terminal's hostname displayed as: 

    xilinx@pynq:~$

![](https://image.ibb.co/mLFXQx/Screen_Shot_2018_02_22_at_8_50_28_PM.png)

You are now inside the board! From now on, accessing your board when connected can be achieved from the terminal by simply typing `sudo minicom` and providing your root password. Calling `pwd` should confirm that you are currently in the directory `/home/xilinx`. If you are unfamiliar with using the Linux command line, be sure to check out these pages on [some fundamental commands](https://www.davidbaumgold.com/tutorials/command-line/#basic-utilities) and [helpful shortcuts](https://lifehacker.com/5743814/become-a-command-line-ninja-with-these-time-saving-shortcuts).

`CTRL-A Z` will display the help menu in Minicom, and `CTRL-A X` will exit the Minicom session.

_Note: If for some reason you're unable to install Minicom, the Screen utility can be used to navigate your board just the same by entering this command in your terminal:_
 
    sudo screen /dev/ttyUSB1 115200,cs8

![](https://image.ibb.co/gUaXQx/Screen_Shot_2018_02_22_at_8_49_09_PM.png)

***

## Simple Peripheral Manipulation
Now that you have gained access to the board's Linux kernel, let's check out how to use some of the [Pynq package](https://pynq.readthedocs.io/en/v2.1/pynq_package.html)'s libraries and modules for controlling onboard peripherals. Although several packages already exist for implementing control over external peripherals (i.e. HDMI), this wiki will focus on controlling the following peripherals within the [pynq.lib package](https://pynq.readthedocs.io/en/v2.1/pynq_package/pynq.lib.html) specifically:
*  4 LEDs ([source](https://pynq.readthedocs.io/en/v2.1/pynq_package/pynq.lib/pynq.lib.led.html))
*  4 push Buttons ([source](https://pynq.readthedocs.io/en/v2.1/pynq_package/pynq.lib/pynq.lib.button.html))
*  2 RGBLEDs ([source](https://pynq.readthedocs.io/en/v2.1/pynq_package/pynq.lib/pynq.lib.rgbled.html))
*  2 Switches ([source](https://pynq.readthedocs.io/en/v2.1/pynq_package/pynq.lib/pynq.lib.switch.html))

Super user/root permission is required for most board peripheral values to be changed, so often scripting in this environment will need the `su` command to be executed first (to avoid having to preface every other command with sudo). **The root password for xilinx@pynq is** `xilinx`, and you should now see 

    root@pynq:/home/xilinx# 

as the displayed terminal user.

![](https://image.ibb.co/bBTmkx/Screen_Shot_2018_02_22_at_8_50_28_PM_copy.png)

_Note: While it typically is okay to operate as the root user, be aware that the password-prompting security measures regarding `su` and `sudo` commands exist for a reason. As root, it can be easy to accidentally cause some damage to your PYNQ, so always be cautious of your actions as root and use the `exit` command to return to normal user when root permissions are unnecessary._


### Python3.6 Command Line Interpreter
Let's get started with some line-by-line, real-time interpreted programming. Simply enter `python3.6` in the command line (prepend `sudo` if not root@pynq) to start the Python3.6 interface. Each line will either display a `>>>` for a single line command or `...` for block statements, such as conditionals and loops. 

Input the following code, one line at a time and using 4 spaces for indentations, as a demo:

    >>> from pynq.lib import RGBLED, Switch
    >>> from time import sleep
    >>> rgb0 = RGBLED(4)
    >>> sw0 = Switch(0)
    >>> count = 0
    >>> while count < 8:
    ...    if sw0.read():
    ...        rgb0.write(count % 8)
    ...        count = count + 1
    ...        sleep(1)
    ...        rgb0.off()
    ...
![](https://image.ibb.co/gZ4j5x/Screen_Shot_2018_02_19_at_7_51_41_PM_2.png)

Now if you flip the onboard switch labeled SW0 to its on position, the red-green-blue LED directly above it will cycle through all 8 of its color codes. Turning the switch to its off position before the program has ended will simply pause the color counter until turned on again. After terminating the loop, another `>>>` will appear on the next line. Type `exit()` to quit the Python3 interpreter.

Using `python3.6 yourScriptName.py` is a fine method for quickly checking for any syntax and runtime errors in a .py file, as well as testing for functionality.



### IPython Shell
As opposed to using the Python interpreter, the PYNQ-Z1 also gives the option of using its embedded IPython shell for the same purpose. Personally, I think the IPython interface is much friendlier for editing and fixing lines or blocks of code than the raw Python3.6 interpreter (which can be extremely tedious). 

Let's try out another, more advanced LED toggling exercise. Enter `ipython` in the terminal (prepend `sudo` if not root@pynq) and give it a few seconds to initialize the interactive Python interpreter. Input code lines/blocks are represented with `In []:` and program output values as `Out []:`, and next lines for functions and loops will automatically indent for you. Here's the next demo code to input:

    In [1]: from pynq.lib import LED, Button, Switch
    In [2]: from time import sleep
    In [3]: leds = [LED(i) for i in range(4)]
    In [4]: btns = [Button(i) for i in range(4)]
    In [5]: def zero():
       ...:     leds[0].toggle()
       ...:     sleep(.5)
       ...:
    In [6]: def one():
       ...:     leds[1].toggle()
       ...:     sleep(.5)
       ...:
    In [7]: def two():
       ...:     leds[2].toggle()
       ...:     sleep(.5)
       ...:
    In [8]: def three():
       ...:     leds[3].toggle()
       ...:     sleep(.5)
       ...:
    In [9]: periphs = { 0 : zero,
       ...:     1 : one,
       ...:     2 : two,
       ...:     3 : three,
       ...: }
    In [10]: while not Switch(0).read():
        ...:    for p in periphs:
        ...:        if btns[p].read():
        ...:            periphs[p]()
        ...: 

After running this code, while the SW0 switch remains in its off position, pushing any of the four buttons (labeled BTN0 - BTN3) will toggle its respective LED above the button on and off. To end this program, flip SW0, then `exit()` to quit the IPython shell.

There is a particularly useful functionality that can be taken from this program's code. Despite the Python language's absence of any equivalent `case / switch` statement commonly used in other programming languages, we have implemented a workaround for that using a **dictionary** that we called `periphs`. This dictionary (a collection of key-value pairs) maps number values to their corresponding function calls that we defined for each LED. It would be wise to add this to your Pythonic utility belt!

***

## Scripting with Vim
### Vim
Obviously, these command line interpreters are quite limiting for writing effective programs, so let's move on to a bonafide text editor that has withstood the test of time: [Vim](https://coderwall.com/p/adv71w/basic-vim-commands-for-getting-started) (a.k.a. Vi-iMproved).

_Note: If preferable, any other screen editor programs similar to Vi (i.e. [Nano](https://wiki.gentoo.org/wiki/Nano/Basics_Guide), [Emacs](https://www.cs.colostate.edu/helpdocs/emacs.html)) can be used instead. This wiki is not designed to teach you how to use any of these editors, so if unsure of the utility commands for a program just click the link that its name is attached to above._

Vim does not have many of the conveniences that are included with most text editors (i.e. Sublime) and IDEs (i.e. IntelliJ), most frustratingly would be the inability to click for moving your cursor to another line. After all, it's best for the editor to be as minimalistic as possible when working on a constrained embedded system as we are. However, once successful with the File Transfer section at the bottom of this wiki, feel free to use any programming environment of your choice!

Until then, let's design a script to continuously poll for peripheral feedback as this is will undoubtedly be a very necessary characteristic when developing your project's embedded software.

### Polling Script
First off, let's make a directory to hold our scripts. At `/home/xilinx`, input `mkdir scripts` and then `cd scripts` to move into the new directory. Now (as root@pynq, or prepend `sudo`) input the command

`vim pollscript.py`

to create our new script. Switch to INSERT mode in Vim (press i) and enter the following code:

    import time
    from pynq.lib import LED, RGBLED, Button, Switch
    
    rgbs = [RGBLED(i) for i in range(4,6)]
    leds = [LED(i) for i in range(4)]
    btns = [Button(i) for i in range(4)]
    sws = [Switch(i) for i in range(2)]

    while True:
        [l.off() for l in leds]
        [r.off() for r in rgbs]
        while sws[0].read() and not sws[1].read():
            for i in range(1,5):
                rgbs[0].on(i)
                rgbs[1].on(5-i)
                leds[0].toggle()
                leds[2].toggle()
                sleep(.5)
  
        while not sws[0].read() and sws[1].read():
            for i in range(4,8):
                rgbs[1].on(i)
                rgbs[0].on(8-i)
                leds[1].toggle()
                leds[3].toggle()
                sleep(.5)
 
        while sws[0].read() and sws[1].read():
            for i in range(1,8):
                [r.on(i) for r in rgbs]
                [l.toggle() for l in leds]
                sleep(.5)

        if btns[0].read() or btns[1].read() or btns[2].read() or btns[3].read():
            break

Press `ESC` and enter `:wq` to save and exit the file. You can now run the command `python3.6 pollscript.py` to execute the program (or reveal any typos you may have made) and see what all it does.

While running, flipping the switches SW0 and SW1 on and off separately will perform different variations of a PYNQ light show, and flipping both of them off will make all LEDs go dark. However the program is still running in this state and the 3 light show subroutines can be activated again at any time by the flip of a switch, and you'll notice that the command line is unavailable due to the `while True:` infinite loop. Pressing any of the 4 push buttons will terminate the running script, disabling any peripheral responses from triggering LED manipulation.

Polling for user inputs or process callbacks like this is very simple, but it would be a lot more useful to have a script poll for feedback without
A) requiring manual execution via `python3.6 pollscript.py`, and
B) rendering our command line useless.

So how can we resolve these limitations? Configure our script to launch at boot time, of course!

***

## Configuring a Script to Execute on Startup
It is likely that most routines you write for controlling your embedded system will need to implemented as startup scripts, so let's get right to it.

**(To Run Script Directly After Board's Boot Process)**

Now that we have our target Python script finished, we'll need to craft a Bash script to launch it: 
1. Navigate (still as root@pynq) to `/etc/init.d`
2. Enter `vim startup.sh` on the command line (can be a .sh or .py extension, does not matter)
3. Within Vim, fill your startup script with the following lines of commands:
    
    `#!/bin/bash`

    `#/etc/init.d/startup`

    `echo "Welcome to the PYNQ-Z1! Enjoy your visit."`

    `/opt/python3.6/bin/python3.6 /home/xilinx/scripts/pollscript.py`

![](https://image.ibb.co/eMOcQx/startup_shell_script.png)

4. Save file and exit Vim
5. Set script as executable: `chmod +x /etc/init.d/startup.sh`
5. Set to execute at system boot: `update-rc.d startup.sh defaults 100`

Now you can test your new shell script using `bash startup.sh`, which should print the "Welcome to the PYNQ-Z1!" message to the terminal and execute the same polling light show program that was run in the previous section.

To test the boot-time execution of your script, enter the command `reboot` in the terminal to simulate a board reboot. After the PYNQ finishes booting back up, flipping either switch at any time (prior to any of the board's button being pushed) should cue the light show. Notice that your terminal's command line is now also free to use while `pollscript.py` is still running.

Additional calls to scripts can be added into your startup Bash script in `/etc/init.d` for different purposes down the road, and logging features can be easily implemented as well.


**(To Run Script Concurrently With Kernel Initialization)**

For situations where you need certain configurations made before the board is "set up" and ready to be used, or if you need a process to run ASAP after flipping on the power switch and display outputs at the same time as the typical list of extensive Pynq initialization print statements, then use the following method rather than `init.d`:
1. As root user, make your pollscript.py file executable if not already (`chmod +x /home/xilinx/scripts/pollscript.py`)
2. Open the file `/etc/rc.local` for editing and add this line of code right above the `exit 0`:
    
    `/opt/python3.6/bin/python3.6 /home/xilinx/scripts/pollscript.py`

If you'd like a demonstration of exactly when your script will run during the startup process, simply insert any sort of print statement into pollscript.py. Upon issuing the `reboot` command in the terminal, watch the terminal display and wait to see your message string render once /etc/rc.local compatibility has started. This method ensures your script process will execute on a background thread sooner than it would if using the first method detailed above.

## File Transfer
If writing code outside of the Linux kernel running on the board, there are two options for moving that file onto the board (or pulling files from the board): serial file transfer or Ethernet file transfer. Both of these methods have their own particular obstacles to overcome thanks to the Georgia Tech OIT's stringent network security. Either way, setting up your board for file transfers will require a trip to the lab or access to a private network (or, if you get lucky, you may find a cooperative Ethernet jack on a wall in one of the older buildings on campus).

### Preparation Steps
The primary reason I directed this tutorial to use Minicom as our terminal emulator rather than Xterm or Screen or Picocom is due to its integrated capability for X/Y/ZModem file transfer protocols, particularly for ZModem. Transferring files with Minicom can be done offline, making it more convenient for on-campus, out-of-lab work than using an Ethernet connection to your board (requires ****Internet Sharing**** to have your PC act as a bridge to Wifi, which isn't possible on GTwifi due to its 802.1X protection -- _however_ Internet Sharing can be implemented on the GTRI wifi network). 

Unfortunately, though, you will still need to get your board hooked up with an Internet connection at least once to install a serial file receiving client (Minicom) on the PYNQ itself for any file transfers to occur. If you have the credentials to access GTRI wifi or any private wifi network (maybe at a friend's or your parents' house...possibly even McDonalds?), then you can follow [this Internet Sharing walkthrough](https://superuser.com/questions/1121264/share-wireless-internet-connection-from-mac-os-x-to-linux-computer-via-unmanaged?rq=1) for providing your PYNQ with an Internet connection (works with a Thunderbolt-Ethernet dongle if laptop has no Ethernet port). Else, make your way over to the VIP lab in Van Leer and follow the steps detailed below.

_Note: there is another method for installing Minicom directly on your SD card via `chroot` [covered in this small walkthrough on chrooting](https://github.gatech.edu/llerner3/vip/wiki/Shell-Scripts#chroot), but it may require some assistance from an instructor_

1. Configure your computer with a static IP address ([follow this brief tutorial](http://pynq.readthedocs.io/en/latest/appendix.html#assign-your-computer-a-static-ip))
2. In your Ubuntu Desktop / VM's console, create a Xilinx host alias for easier remote access in the future:
    * Create a user SSH config file as such  ![](https://image.ibb.co/cvMaCc/ssh_config.png)
    * Add the following to the config file, then save and exit        

    ![](https://image.ibb.co/gobmJH/host_alias.png)
    
    * Finally, with the command `sudo vim /etc/hosts`, add a new line under the first two lines (which describe localhost and your machine's hostname, likely your username) and input `192.168.2.99     pynq` in the same format as the two lines above it. Assure there is an empty line between <your IP> <your hostname> and the pynq IP line.
    * If in the lab or somewhere with functional Ethernet ports: (not guaranteed to work)

        i) Use an Ethernet cable to directly connect your computer to the wall-mounted Ethernet hub (or NetGear gigabit switch)

        ii) Connect another Ethernet cable to the same wall-mounted hub or switch, plugging the other end into your board

    * Else if somewhere with access to a private wifi network: (guaranteed to work)

        i) Directly connect your PYNQ to an Ethernet port (or dongle) on your computer

        ii) Ensure Internet Sharing has been enabled as detailed above in this section if in a VM

3. Power the board on and after it finishes booting up, test its connection to the network with either `ping pynq` or `ping 192.186.2.99`. No errors or packets losses will indicate that network connection was successful; otherwise, this will require some troubleshooting, but ought to work if environment configured properly (test your own connection with `ping 8.8.8.8`, the Google IP address, to help determine on which end the error lies)

The following sections will require a working network connection.

### Serial File Transfer
As previously mentioned, transferring files back and forth between your computer and PYNQ board can be done without an Internet connection, but will require the previous steps to have been executed succesfully for an initial, one-time connection necessary for installing Minicom on your board to serve as our file receiver & transmitter client within the Xilinx Linux kernel.

Connect to your board using Minicom or SSH (latter is explained in the next section) and run the command `sudo apt-get install minicom`. On-campus network may prohibit your access to "ports.ubuntu" for accessing the remotely hosted install files, though, in which case this will need to be done on a private wifi network (with a direct Ethernet connection between your laptop and PYNQ board). As I said, many school network obstacles make this a laborious process.

If ever able to successfully get Minicom installed on your board, you will be able to write all project code files in any IDE of your choosing on your native machine and send them over to the board at whim via Minicom using these commands (while Minicom is running and acting as `xilinx@pynq:~$`):

**Sending file from PC -> PYNQ:**

    - CTRL+A S
    - Select `zmodem`
    - Search directories for target file
    - Tag the file with `SPACE`
    - Send tagged file with `ENTER`

![](https://image.ibb.co/fVcAdH/minicom_send.png)

**Receiving file from PYNQ -> PC:**

    - CTRL+A R
    - Select `zmodem`

![](https://image.ibb.co/jhfJXc/minicom_receive.png)

### SSH File Transfer: SCP (Secure Copy Protocol)
SCP uses Secure Shell (SSH) for data transfers between hosts on a network.

If successfully connected to the network and the `.ssh/config` file that you created earlier is functioning as it should be, you can connect to the board by simply running

    ssh xilinx@pynq

else, this is the equivalent command for accomplishing the same task:

    ssh xilinx@192.168.2.99

A successful connection should be met with a prompt for the Xilinx password, which is also `xilinx`. This will enable the same capabilities for navigating and scripting within your board as we achieved using Minicom, although Ethernet connections will always be required for this.

**SCP to get file from PYNQ -> PC:**

    syntax:   scp <hostname>@<remote host>:<file name> <some local directory>

![](https://image.ibb.co/dbADyH/Screen_Shot_2018_02_22_at_8_57_36_PM.png)

**SCP to send file from PC -> PYNQ:**

    syntax:   scp <local path/file name> <host>@<remote>:<remote directory>

![](https://image.ibb.co/kxkP5x/Screen_Shot_2018_02_22_at_8_58_52_PM.png)

_Reminder: if xilinx@pynq ever fails to be recognized, interchange it with xilinx@192.168.2.99_


***

_A third option may exist by connecting a flash drive containing your files to the board's USB port and accessing them internally, or possibly even connecting a wifi or bluetooth component to the board for communications and file transfers, but none of these options have been explored as of yet._