# Multi-Modal Mean (MMM)
## Overview
Multi-Modal Mean is a form of background subtraction that utilizes historical pixel data to determine foreground and background objects. Based on this information, additional software can be used to identify foreground objects and utilize the resulting frames for further analysis. In addition to its extensive use of background subtraction/foreground detection, MMM can be used to actively censor a frame to ensure the privacy of those included in the frame, which is what this specific implementation of MMM will focus on.

## Basic Functionality
At the highest level, MMM analyzes each pixel in a single frame and compares it to a set of modes associated with that pixel. With each pixel, if the color represented by the pixel falls with certain bounds of the mode, the mode's frequency count is incremented. The frequency count of each mode denotes the number of frames that the pixel displayed a color close to the mode's color value. If the current color of the pixel cannot fit into any of the current modes of the pixel, then a new mode is created, and the frequency is set to one. This process is repeated for each pixel and each frame. The number of modes the pixel has can determine if the pixel represents a foreground object, or is part of the background.

The following figures describe this process.
The frame is loaded. For the purposes of this example, a single pixel is observed to highlight the functionality of MMM.
![](https://github.gatech.edu/llerner3/vip/blob/VIP_Fall2016/fpga/sw/apps/ev/mmm/Slide2.JPG)
The pixel is read in the first frame.
![](https://github.gatech.edu/llerner3/vip/blob/VIP_Fall2016/fpga/sw/apps/ev/mmm/Slide3.JPG)
Another frame is loaded. Notice the pixel color has changed.
![](https://github.gatech.edu/llerner3/vip/blob/VIP_Fall2016/fpga/sw/apps/ev/mmm/Slide4.JPG)
The last frame for this example is loaded. The pixel has returned back to its original color.
![](https://github.gatech.edu/llerner3/vip/blob/VIP_Fall2016/fpga/sw/apps/ev/mmm/Slide5.JPG)
The next image shows how the data is allocated into frames based on the colors of the pixel. Before the individual walks in front of the building, the bush occasionally comes in front of the building, resulting in the pixel becoming green. When the individual walks in front, a new mode is created to account for the purple person. Eventually, the person leaves the region occupied by the pixel, and the color of the building is read and allocated into the first mode of the pixel. In total, there are 3 modes the pixel takes on.
![](https://github.gatech.edu/llerner3/vip/blob/VIP_Fall2016/fpga/sw/apps/ev/mmm/Slide6.JPG)

## Real-World Data
The next image shows four frames inputted and ouputted by MMM functions. The top left is the original frame inputted into the program, the top right is the foreground frame, the bottom left is the background frame, and the bottom right is the predominance map.
![](https://github.gatech.edu/llerner3/vip/blob/VIP_Fall2016/fpga/sw/apps/ev/mmm/00543%20(from%20klaus_high).jpg)

### Description of Frames
Original Frame: This is the unaltered frame inputted into the MMM program. This frame comes directly from the camera and is processed by the various MMM functions.
Foreground Frame: Based on the number of modes contained by the pixel, the object is either considered a foreground object or not. Only foreground objects are displayed and all other pixels are blacked-out.
Background Frame: This frame shows all pixels and sets the color to the color represented by the mode with the highest frequency.
Predominance Map: The predominance map shows how many modes each pixel has using a specific color code. In general, the blue objects have the least number of modes, green have the second least, yellow have the second most, and red has the most number of modes.

## Comparison of MMM to other Background Subtraction Methods
The comparison of MMM to other background subtraction methods is shown below.
![](https://github.gatech.edu/llerner3/vip/blob/VIP_Fall2016/fpga/sw/apps/ev/mmm/Comparison.PNG)

In terms of performance, the below table outlines how MMM compares to other popular methods.
![](https://github.gatech.edu/llerner3/vip/blob/VIP_Fall2016/fpga/sw/apps/ev/mmm/ComparisonData.PNG)

## Current Implementation
The current implementation was created for the purpose of demoing MMM's functionality. As a result, a webcam is utilized to provide frames, and the C functions and data are properly handled in the C++ main code. To handle the change in language, "FrameBuffer" data is transferred into a "Mat" object to utilize the "imshow" function.

Additionally, in the original implementation a video feed is divided into frames and saved as separate using an accompanying python script. These images are then individually loaded into the program and a single frame is created that displays the 4 different frames shown above. For the current implementation, this part of the main code was redone; the frames, instead of being saved as jpeg images in a directory, were loaded directly from the webcam into the program (with a quick conversion of "Mat" object data into a "FrameBuffer," and the output frames were shown in realtime in separate windows.

Lastly, the decimation of the cells BGM was not conducted in the current implementation. Decimation of the cells reduces the number of modes by deleting modes that have counts under a certain threshold, thereby freeing up memory. This is done after certain number of frames have been processed in the original implementation.

## Future Work
In terms of finishing up the implementation for use as a finl product, there are very little modifications that need to occur to the current implementation. First, the correct camera has to be chosen and the data being outputted from the camera has to be handled appropriately so that it can be inputted into the current code.

Next, the decimation of the BGM has to be incorporated. This can be done by creating a simple counter and decimating the BGM after a certain number of frames have been processed.

Lastly, to display a temporarily static field of interest, MMM has to run for a set time to collect data and determine the number of modes of each pixel. Then, based on a determined threshold, a mask can be created to apply to all successive frames.

### Dr. Linda Wills' Research
http://www2.ece.gatech.edu/research/pica/MMBG.html (source of info and images)
