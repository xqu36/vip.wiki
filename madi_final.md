# Incorporating Camera in Hardware via HDMI
## Overview
**Purpose:** The Smart Cities project involves creating a device to detect trains, so a camera is needed to stream video and implement embedded vision algorithms in the hardware. This wiki is intended to explain the process of incorporating the camera in hardware in a way that allows for video data to be analysed while streaming.

[Pynq Video](http://pynq.readthedocs.io/en/v2.1/pynq_libraries/video.html) - Website used for reference, created for PYNQ 2.1

## Choosing a Camera
**A suitable camera must have the following ports:**
* USB for power
* HDMI out for video

The camera used in this case was  the [SJ4000 Action Camera](https://www.lightinthebox.com/p/sjcam-original-sj4000-action-camera-1080p-full-hd-sports-action-camera-camcorder_p4754375.html?prm=1.3.5.6)

<img src="images/PYNQ_camera/sj4000camlabeled.jpg" width=400>

**Fig. 1** SJ400 Action Camera

It is powered via USB and has an HDMI port for video streaming. Note that the data pins of the USB must not be used or else the video streaming will be overridden by a different screen.

**Additional notes about the camera:**
For this project, some settings on the camera must be adjusted.
* TV Mode should be ON
* Time Out should be NEVER
* Resolution should be 1280x780

## Configuration of the Camera, PYNQ board, and Monitor
### Python Script
First, connect the PYNQ board to Putty. The following Python script can be written on the PYNQ SD card to control video streaming via HDMI. Note that this is used for PYNQ version 2.1.

Import the base overlay and PYNQ video from the PYNQ library. Set variables stop and userinput.

    from pynq import Overlay
    from pynq.lib.video import *

    stop='s'
    userinput='A'

To stream video normally, use the base overlay ("base.bit"). Otherwise, use a modified overlay (like "top.bit"), shown in line 2. Depending on which overlay you would like to use, modify the code to use either the base overlay or a different overlay (like "ol"). Note that the code in lines 3 and 4 must be consistent with the overlay that you would like to use. 

    #base = Overlay('base.bit')
    #ol = Overlay("/home/xilinx/pynq/overlays/base/top.bit")
    hdmi_in = base.video.hdmi_in
    hdmi_out = base.video.hdmi_out

    hdmi_in.configure()
    hdmi_out.configure(hdmi_in.mode)

Create two if statements. The first one initiates and continues video streaming as long as the user does not input the value of the variable stop. The second one stops video streaming if the user inputs the stop value, which in this case is 's'.

    if userinput != stop:
	     hdmi_in.start()
	     hdmi_out.start()
	     hdmi_in.tie(hdmi_out)
         userinput = input()

    if userinput == stop:
	     hdmi_in.stop()
	     hdmi_in.stop()
	     del hdmi_in
	     del hdmi_out

----
### Set-up
The PYNQ board should be connected to the laptop/computer with the Python script via USB. The camera should be already charged or being charged via USB through an external power source. The HDMI port of the camera should be connected to the HDMI-in port on the PYNQ. Lastly, the monitor should be connected to the HDMI-out port on the PYNQ.

<img src="images/PYNQ_camera/camerasetup_label.jpg" width="700">
<img src="images/PYNQ_camera/setuplabel.jpg" width="750">

**Fig. 3a & 3b** System set-up for video streaming

## Adding an IP to the Video Pipeline
### Divide IP Block
To find out where an IP should be placed within the PYNQ block diagram, a test IP block was created on Vivado using Verilog that divides RGB values by two. 

Create a module called divide with a 24-bit RGB input and a 24-bit RGB output. Each color is 8 bits and is set as a wire.

    module divide(
        input [23:0] rgb,
        output [23:0] div_rgb
        );
    
          wire [7:0] red;
          wire [7:0] green;
          wire [7:0] blue;
  
Right shift each color to divide the values by two.

          assign red = rgb[23:16]>>1;
          assign green = rgb[15:8]>>1;
          assign blue = rgb[7:0]>>1;
          
          assign div_rgb = {red, green, blue};

    endmodule
----
### Test Bench
A test bench was created to test the Divide IP. Each RGB value consists of two hexademical digits. (First two are red, second two are green, third two are blue.) The variable rgb is the input and rgb_div is the output. Values are rounded down after division.

<img src="images/PYNQ_camera/divide_example_cropped.JPG" width="850">

**Fig. 4** Divide test bench

In the image above, the first rgb test value was 000000 (red=0, green=0, blue=0), which output rgb_div as 000000. The second test value was ff00001 (red=255, green=0, blue=1), which output rgb_div as 7f00000 (red=127, green=0, blue=0). The signals hsync, vsync, and vde remain unchanged.

----

### Block Placement
In order to implement embedded vision algorithms in the hardware, it is necessary to determine the proper location to place IP blocks within the PYNQ's configuration. The placement should allow for algorithms to analyse RGB data as the video is streaming. 

In order to determine the correct placement for these algorithms, the divide IP Block was used for testing. The divide block ("divide_0") was first placed between the "dvi2rgb_0" and "color_swap_0" blocks (video>hdmi_in>frontend), passing three additional inputs through unchanged (hsync, vsync, vde).

<img src="images/PYNQ_camera/divideblock_circle.jpg" width="700">

**Fig. 5** Block diagram of initial IP block placement

However, when tested, the system did not output the desired result of divided RGB values. Instead, it created a bug in the video streaming that caused the video to rotate between normal color and 2 different color alterations. 
 
## Next Steps
The IP Block most likely needs to be placed after the pixel_pack block and should be an AXI-stream IP. The block can be created in Vivado HDL. The new system should be tested to make sure that the RGB values are divided in the output.

<img src="images/PYNQ_camera/pixelpack_circle.jpg" width = "700">

**Fig. 6** Block diagram showing pixel_pack location

Once the correct location for IP blocks is determined, embedded vision algorithms specific to the Smart Cities project can be placed at that location. The desired result is a system that implements train detection algorithms on the PYNQ board with data actively streaming from the camera.