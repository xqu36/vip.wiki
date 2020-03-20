## Part 1: Getting your device DNA ##

Step 1: Open Vivado by typing "vivado" in the console. If this does not work, Vivado is not installed correctly and needs to be re-sourced or re-installed. Look at [this](https://github.gatech.edu/llerner3/vip/blob/master/tutorials/FPGA%20Tutorial%201.pdf) for Vivado setup instructions.

![](images/security_images/whitelist/addingToWhitelist/step1.png)

Step 2: Open any project you already have, or create a new RTL one (it doesn't matter, as long as you can access and open the Hardware Manager in the project)

![](images/security_images/whitelist/addingToWhitelist/step2.png)

Step 3: Plug in your PYNQ board and turn it on.

Step 4: In the flow navigator (the column on the left), go all the way to the bottom and open the "PROGRAM AND DEBUG" tab. Then click "Open Hardware Manager" and you should see something like this:

![](images/security_images/whitelist/addingToWhitelist/step4.png)

Step 5: Click the "Auto Connect" button, boxed in green in the picture above. If this doesn't do anything, make sure your PYNQ board is plugged in and turned on.

Step 6: With the board connected you should see something like the photo below. Click the item in the list that begins with x then has a string of characters. In the "hardware device properties" the title should now reflect what you clicked (shown below).

![](images/security_images/whitelist/addingToWhitelist/step62.png)

Step 7: Fully expand the hardware device properties by clicking on the words. Then, expand the REGISTER then EFUSE arrows. DNA_PORT is your device DNA that you would put into the whitelist.

![](images/security_images/whitelist/addingToWhitelist/step7.png)

Step 8: Convert the DNA_PORT from hex to binary. I use [this tool](https://www.rapidtables.com/convert/number/hex-to-binary.html). You will now have a binary number.

![](images/security_images/whitelist/addingToWhitelist/step8.png)

Step 9: Paste your binary number into your whitelist file, replacing any one of the all 0's rows except the top one (which should stay all 0s). Pad it with 0s at the left until it is the same length as the rest of the entries.

![](images/security_images/whitelist/addingToWhitelist/step9.png)
![](images/security_images/whitelist/addingToWhitelist/step92.png)

Now that we have your Device DNA, we want to rebuild the base overlay with it included so your PYNQ board will pass the whitelist test!

## Part 2: Reconfiguring the Base Overlay ##

Step 1: Get the base overlay from GitHub. Don't get it from another source since it won't include the whitelist IP if you don't get it from here.

Step 2: Open Vivado and open the base overlay project.

![](images/security_images/whitelist/addingToWhitelist/step2.png)

Step 3: Open the project settings and clear the IP cache in the IP section of the settings.

![](images/security_images/whitelist/addingToWhitelist2/step32.png)
![](images/security_images/whitelist/addingToWhitelist2/step32.png)

Step 4: Go into your file system and locate the project folder. It should be in a folder called "base" and look like this:

![](images/security_images/whitelist/addingToWhitelist2/step4.png)

Step 5: Open base.runs, and locate the "synth" folder for the whitelist checker. It will be something along the lines of "system_whitelistChecker_0_1_synth_1". Delete this folder.

![](images/security_images/whitelist/addingToWhitelist2/step5.png)

Step 6: Delete the whitelist source file, so we can replace it with ours. Navigate from the project directory to base.srcs/sources_1/bd/system/ipshared.

![](images/security_images/whitelist/addingToWhitelist2/step6.png)

Step 7: Go to this folder in your terminal and there should be a lot of hex-named folders. Find the whitelist files by running the command (find . -name "whitelist*"), and delete just the .mem files.

![](images/security_images/whitelist/addingToWhitelist2/step7.png)

Step 8: With those files removed, attempt to synthesize the project. It should fail.

![](images/security_images/whitelist/addingToWhitelist2/step8.png)

Step 9: Open the messages of the run (green box) to see the error. Look for one that refers to whitelist.mem and open the link (yellow box). The path boxed in yellow is where to put the new whitelist.mem file.

![](images/security_images/whitelist/addingToWhitelist2/step82.png)

Step 10: Put whitelist.mem in this directory.

![](images/security_images/whitelist/addingToWhitelist2/step10.png)

Step 11: Generate the bitstream. Now you should receive no error and successfully create a bitstream with your device DNA in the whitelist!

![](images/security_images/whitelist/addingToWhitelist2/step11.png)

Step 12: For more on getting the bitstream loaded on a PYNQ board, see this wiki: [[How To: Extend the Pynq Z1 Base Overlay and Utilize MMIO for BRAM Accesses]]