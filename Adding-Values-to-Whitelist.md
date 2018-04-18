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

Step 9: Paste your binary number into your whitelist file, replacing any one of the all 0's rows except the top one. Pad it with 0s at the left until it is the same length as the rest of the entries.

![](images/security_images/whitelist/addingToWhitelist/step9.png)
![](images/security_images/whitelist/addingToWhitelist/step92.png)

Now that we have your Device DNA, we want to rebuild the base overlay with it included so your PYNQ board will pass the whitelist test!

## Part 2: Reconfiguring the Base Overlay ##