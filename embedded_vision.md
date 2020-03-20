# Goal
Create  an embedded vision algorithm to detect pedestrians in a cross-walk and loiter areas as they prepare to enter the cross-walk. Then use this algorithm to alert cars to the presence of these individuals.

# Implementation
## Voting System  
* Apply multiple object classification methods detected object
* Use methods to vote on objects identity
* The more accurate the method the more votes its classification worth

![path-classifier-flow](https://github.gatech.edu/storage/user/3272/files/5c364530-079a-11e6-9c5f-e0ae06c3dbac)  

## [Segmentation: Size (#52)](https://github.gatech.edu/llerner3/vip/issues/52)  
* Distinguish foreground objects by size
* Can be done in two ways
  - connected component bounding-box size
  - pixels in each connected component  

## [Segmentation by Shape (#53)](https://github.gatech.edu/llerner3/vip/issues/53)
* distinguish foreground objects by shape
* if that object size greater than a threshold size use its shape to determine if pedestrian or car 
 - car : width > height  
 - pedestrian: height > width  

## [Foreground Object Counting (#105)](https://github.gatech.edu/llerner3/vip/issues/105)  
* Counts the number of objects (connected components) and gives their centroids/positions
 - The centroids of each object is calculated based on the centroid of the bounding box of the detected object.
* Used as basis of segmentation algorithms  

## [Segmentation: Car Classification (#136)](https://github.gatech.edu/llerner3/vip/issues/136)  
* Haar detection is used to establish confidence on objects that are perceived as vehicles based on its size.
 - Used only to detemine whether the detected object is a vehicle  or not.
* Implement car classification through Haar detection
 - Run Haar detection on objects of certain size.
 - If Haar detects the object as a vehicle, more votes will be added to identify the object as a vehicle.
 - If Haar does not detect the object as a vehicle, votes will be lost to identify the object as a vehicle.

## [Create 'Car Path' (#138)](https://github.gatech.edu/llerner3/vip/issues/138)  
* path of traveling cars
* Implemented in three ways
  - "Or" ing - or car frames to build path
  - running average- use accumulateWeighted() opencv algorithm
    -- more faint path than other implementations
  - queue - made of finite number of cars- updated for most recent data
* if object of size typical to car in car path votes added in car category  

## [Create 'Pedestrian Path' (#139)](https://github.gatech.edu/llerner3/vip/issues/139)  
* Create path of pedestrians
* Help to determine what areas of the image make up the crosswalk.

## [Create 'Pedestrian Danger Path' (#141)](https://github.gatech.edu/llerner3/vip/issues/141)
* Results can be seen on issue.
* Formation
 - First, Car Path is modified so that sidewalk is removed. To do so, pixels from the initial Car Path are sampled and average RGB values are calculated. Then, Threshold windows are created with the average RGB values as the medians. The Car Path image is then split into RGB frames, thresholded with the respective windows, and merged back together.
 - Second, the intersection of the modified Car Path and Pedestrian Path is found. This is the Pedestrian Danger Path.
* Pedestrians on the Danger Path are recognized and a boolean value is output.

# Issues
## Failed Strategies
* [Crosswalk Detection (#48)](https://github.gatech.edu/llerner3/vip/issues/48)
 - After many failed attempts to isolate the crosswalk from an RGB frame, this strategy was aborted. Most significant problem was different RGB values for the road and crosswalk for different lighting or different locations. It was replaced by tracking paths of cars and pedestrians.
* [Segmentation: Color (#57)](https://github.gatech.edu/llerner3/vip/issues/57)
 - Attempt to distinguish foreground objects by color.
 - Color too dependent on the lighting.
 - Color not significant factor of classifying objects.

## Failed Methods
* Otsu's Method
 - Attempted using to extract crosswalk from frame. Wasn't able to isolate crosswalk due to insufficient contrast between road, crosswalk, sidewalk, sky, etc. in image.
* Universal Threshold Values
 - Attempted to find RGB values that isolated road in any image. Different lighting and different locations made for different RGB values of road in different images. Another major issue was detecting the sidewalk in addition to the road.
* Kmeans
 - Like Otsu's method, this method failed because the RGB values of different elements in the frame are not distinct enough to separate the elemnts solely by RGB values.
 - Attempted to use K-means for foreground object counting; however, failed because the method requires the number of clusters to split the set by.
* Houghlines
 - Showed some promise for road detection by drawnig two parallel lines along road. Proved ineffective for any unusual situations (wide, differently colored crosswalk).
* Watershed
 - Similar to Houghlines in that it showed slight promise for some isolated situations. For a standard road with sidewalks on either side and regularly sized and colored crosswalks, this could be an effective method if implemented correctly. For this project, proved insufficient when used with irregular situations.
* Contours
 - Methods, such as findContour and contourArea, were used to detect the contour lines of an object. It showed slight promise because it was able to fully detect the contour lines of an object. However, this method was ineffective when it was used for object detection and for finding the centroid of an object based on its contour lines.
* Distance Transformation
 - The idea showed slight promise when calculating the centroid of each object and detecting the object as a foreground object. The algorithm calculates the distance of each pixel of the object from the background. The idea of using this algorithm was to find the centroid and to detect the object as a foreground object was based on value of the pixel that is furthest away from the background. However, it is very possible that many detect object can have similar, if not the same pixel values. Therefore, there is a possibility that the algorithm may not be able to distinguish one object from another.

# Results
* [Car Path with Queue](https://www.youtube.com/watch?v=v2wKcjIcn7g)
* [Car Path]( https://www.youtube.com/watch?v=cthYttiWp4M)
* [Segmentation by Size]( https://www.youtube.com/watch?v=WuovYh10xUc)  

# Future Work  
## ['Loiter Zone' Detection (#49)](https://github.gatech.edu/llerner3/vip/issues/49)  
* Determine pedestrian waiting areas before entering the crosswalk  

## [Segmentation: Velocity (#54)](https://github.gatech.edu/llerner3/vip/issues/54)  
* Classify objects based on their velocity 
* This will be another tool in the voting scheme

## [Segmentation: Custom (#56)](https://github.gatech.edu/llerner3/vip/issues/56)  
* Combine methods of segmentation to more accurately and consistently classify objects  


# Past Goals
To implement program on ZedBoard utilizing hardware acceleration and USB camera vision to acquire vision oriented statistics
# Setup OpenCV on Visual Studio
https://www.youtube.com/watch?v=e_TQ9c3n_d8
# Vision Algorithms
* Absolute Difference
  - Simply takes the difference of the current frame from the previous frame. This allows you to see objects that have moved. A sample program can be found in the programs section of Embedded Vision.
* Frame Averaging
  - starting with a base frame averages frames together so that moving objects are easily detectable
* Background Subtraction with Gaussian Modeling
  - deals with issue of slightly moving background images
    - leaves on a tree
    - ripples in water
  - most frequently used method of background subtraction
* Color Detection
  - Detects objects by colors. A sample program can be found in the programs section of Embedded Vision. 
* Optical Flow
  - Optical flow is the pattern of apparent motion of image objects between two consecutive frames caused by the movement of object or camera. 
  - It is useful for tracking moving objects.
  - You can use the OpenCV function `calcOpticalFlowPyrLK()` to calculate Optical Flow
  - The Gaussian Mixture-based Background/Foreground Segmentation Algorithm uses Optical Flow
* Blob Detection
  - What is a Blob?
    - A Blob is a group of connected pixels in an image that share some common property ( E.g grayscale value ). In the image above, the dark connected regions are blobs, and the goal of blob detection is to identify and mark these regions.
  - Steps for executing blob detection:
    - Thresholding : Convert the source images to several binary images by thresholding the source image with thresholds starting at minThreshold. These thresholds are incremented  by thresholdStep until maxThreshold. So the first threshold is minThreshold, the second is minThreshold + thresholdStep, the third is minThreshold + 2 x thresholdStep, and so on.
     - Grouping : In each binary image,  connected white pixels are grouped together.  Let’s call these binary blobs.
     - Merging  : The centers of the binary blobs in the binary images are computed, and  blobs located closer than minDistBetweenBlobs are merged.
     - Center & Radius Calculation :  The centers and radii of the new merged blobs are computed and returned.
     - More Information on : http://www.learnopencv.com/blob-detection-using-opencv-python-c/

# Tools
## Hardware
The target hardware system is composed of the ZedBoard and USB Camera. Hardware acceleration is possible through the programming of the FPGA.
### ZedBoard
(add serial connection info pg. 011)

### USB Camera
| parameter | value |
| --------- | ----- |
| Module No.                     | ELP-USB500W02M-L21 |
| Sensor                         | OV5640 (1/4inch ) |
| Max. Resolution                | 2592 (H) *1944 (V) |
| Sensitivity                    | 600mV/ Lux-sec |
| Pixel Size                     | 1.4µm x1.4µm |
| Image Area                     | 3673.6µmx2738.4µm |
| Max. Image Transfer Rate       | 2592x1944@ 15fps MJPEG / 2048x1536@ 15fps MJPEG |
|                                | 1600x1200@ 15fps MJPEG / 1920x1080@ 15fps MJPEG |
|                                | 1280x1024@15fps MJPEG/ 1280x720@ 30fps MJPEG    |
|                                | 1024 x 768@ 30fps MJPEG/ 800 x 600@ 30fps MJPEG |
|                                | 640x480@ 30fps MJPEG /  320x240@ 30fps MJPEG    |
| Camera Board Assembly Technique| SMT (ROSH)|
| Object Distance                | 5CM-100M |
| Resolution                     | 600LW/PH (Center)
| Interface                      | USB 2.0 High Speed |
| Protocol                       | USB Video Class ( UVC ) |
| S/N Ratio                      | 36dB |
| Dynamic Range                  | 68dB |
| Shutter                        | Rolling shutter / frame exposure |
| Package                        | CSP, Bare Die |
| AGC/AEC/AWB/ABF                | Auto |
| Output Formats                 | YUYV/MJPEG |
| Adjustable parameter           | Brightness Contrast Hue Saturation Sharpness |
|                                | Gamma White Balance  Exposure Focus |
| Package                        | LQFN-40pin |
| Lens Parameter                 | Standard 2.1mm, optional 2.5/2.8/3.6/6mm/ FOV(D)170 Degree |
| LED board power connector      | Support  2P-2.0mm socket |
| Power supply                   | USB BUS POWER  4P-2.0mm socket |
| Operating Voltage              | DC5V |
| Power Consumption              | 150mW （VGA）; 200mW （QSXGA) |
| Module Size                    | 38mm × 38mm （compatible 32X32mm）|
| Temperature (Operation)        | -20°C to 70°C |
| Temperature (Stable Image)     | 0°C to 60°C |
| USB Cable                      | 1M(2M/3M/5M Optional) |
| Operating system request       | Win XP/Vista/Win7/Win8 / Linux with UVC（above linux-2.6.26）|
|                                | MAC-OS X 10.4.8 or later/Android 4.0 or above with UVC |
| Certifications                 | FCC and CE |


## Software

### OpenCV
* Camera Calibration
 - Cheap cameras have distortion. The factors that quantify the level of distortion are _constants_.
   Camera calibration is the process of identifying and subsequently rectifying these factors.
 - There are _two_ types of distortion to attempt to correct:
   - **Radial distortion**: Radial distortions are _symmetric_ distortions that are frequently
encountered due to the inherent radial symmetry and profile of lenses.
     - Barrel distortion

       ![](https://upload.wikimedia.org/wikipedia/commons/thumb/6/63/Barrel_distortion.svg/500px-Barrel_distortion.svg.png)


      - Pincushion distortion

![](https://upload.wikimedia.org/wikipedia/commons/thumb/5/5b/Pincushion_distortion.svg/480px-Pincushion_distortion.svg.png)

      - Mustache distortion


![](https://upload.wikimedia.org/wikipedia/commons/thumb/3/3c/Mustache_distortion.svg/600px-Mustache_distortion.svg.png)


    - **Tangential distortion**: Tangential distortions are distortions that arise from the misalignment of the lens and sensing element

 - OpenCv functions of Interest:
   - `undistort`
   - `calibrateCamera`

* Thresholding
 - Thresholding is the simplest segmentation method. If pixel value is greater than a threshold value, it is assigned one value (may be white), else it is assigned another value (may be black). 
* Moments
 - Moments can be used  to calculate the position of the center of the object by taking the 1st order spatial movements around x-axis and y-axis and 0th order central moments of a binary image (white parts (in terms of area)  of an image)
   -X coordinate of the position of the center of the object  =  1st order spatial moment around x-axis /  0th order central moment
   -Y coordinate of the position of the center of the object  =  1st order spatial moment around y-axis / 0th order central moment
   - Moments `moments( InputArray array, bool binaryImage=false )`
       -This OpenCV function calculates all of the spatial moments up to the third order and returns a Moments object with the results.
       - InputArray array - Single channel image
bool binaryImage - If this is true, all non zero pixels are considered as ones when calculating moments.
* Morphological transformations 
  - Morphological transformations are some simple operations based on the image shape on binary images. 
  - Erosion
     - The basic idea of erosion is just like soil erosion only, it erodes away the boundaries of foreground object.A pixel in the original image (either 1 or 0) will be considered 1 only if all the pixels under the kernel is 1, otherwise it is eroded (made to zero). It is useful for removing small white noises. 
  - Dilation
    - It is just opposite of erosion. Here, a pixel element is ‘1’ if atleast one pixel under the kernel is ‘1’. So it increases the white region in the image or size of foreground object increases. Normally, in cases like noise removal, erosion is followed by dilation. Because, erosion removes white noises, but it also shrinks our object. So we dilate it. Since noise is gone, they won’t come back, but our object area increases. It is also useful in joining broken parts of an object.
   - More Information on : http://docs.opencv.org/3.0-beta/doc/py_tutorials/py_imgproc/py_morphological_ops/py_morphological_ops.html
* Lucas-Kanade
 - Algorithm used to calculate optical flow. Idea is to get 9 neighboring pixels and compute the Least Square to find the optical flow
 - From the user's perspective, we give some points to track, we receive the optical flow vectors of those points
 - `calcOpticalFlowPyrLK` is the OpenCV function that calculates the optical flow



### HLS
From [Xapp890](embedded_vision_reference#general-reference)
> The Vivado HLS tool provides a methodology for migrating algorithms from a processor onto the FPGA
> logic. In the context of Zynq devices, this means moving code from the ARM dual-core Cortex-A9 
> processor to the FPGA logic for acceleration. The code implemented with the HLS tool in hardware
> represents the computational bottleneck of the algorithm. This bottleneck can be discovered through
> code profiling.

### Doxygen
(add doxygen info pg. 030)

(add info about hls_video.h and hls_openCv.h pg.013)

# Reference
[Reference](embedded_vision_reference)