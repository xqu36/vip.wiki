## Dense crowd counting (Issues #170)

### Research papers of interest:
***
http://crcv.ucf.edu/projects/crowdCounting/index.php

http://crcv.ucf.edu/papers/cvpr2013/Counting_V3o.pdf

### Methods used but still not suffice for extracting relevant information:
***
**Face Detection using HAAR Cascade:** Work properly on 4 or fewer people detection, but for large scale it does not work properly for detecting people's faces

![](http://i58.photobucket.com/albums/g245/traitran/frame1_zps8yftwdbf.jpg)

Some other images using HAAR Cascade detection:

![](http://i58.photobucket.com/albums/g245/traitran/frame2_zpsn1khjbl7.jpg)

![](http://i58.photobucket.com/albums/g245/traitran/frame10_zpsyktjryqy.jpg)

**Sobel filter:** Getting the edge of objects in an image by calculating the derivative in the x and y direction (Useful for using parallel with Fourier Analysis see section Fourier Analysis below)

![](http://i58.photobucket.com/albums/g245/traitran/sobelFilter_result_zps3fk714ua.jpg)

**Canny Edge:** Detect edges like Sobel Filter using multi-stage algorithm

![](http://i58.photobucket.com/albums/g245/traitran/canny_result_zpsrt5dthcu.jpg)

**Harris Corner:** Detect corners or intersection of lines in an image

![](http://i58.photobucket.com/albums/g245/traitran/harrisCorner_result_zpsmpq0em0n.jpg)

**Frequency of RGB values in a dense crowd image:** show the frequency of a color inside an image, particularly in a dense crowd image where color is repetitive (hair colors, shirts, etc.)


### In progress:
***
### Detection using Fourier Analysis, Head detection and Interest point based counts:

To approach this method, we split the image into even sub-sections.

**Fourier Analysis:** Apply low pass filter and high pass filter on image to get show the frequency of certain objects. In dense crowd, it is the human body and heads that we are looking at.
![](http://i58.photobucket.com/albums/g245/traitran/sobelFiler_result_zpsztd1grlv.jpg)

The following image is being marked with peaks being detected through the sample image, where the blue dots represent the peaks. There is an error where the peak detection stop at the middle of the image instead of going all the way to the edge of the image.(Will be fixed soon)
![](http://i58.photobucket.com/albums/g245/traitran/markMaxLocation_zpsypveiyo7.png)

**Interest Point Based Counts:** Looking for the confidence level for the existence of crowd and assign it a level of certainty whether the crowd exists in the sub-section.

This is useful for saving computational power and increase the accuracy of dense crowd counting as it throws out the unnecessary computation on the image and reduce errors.

For example, if a sub-part of image does not have crowd then we do not have to compute there and can move on to different part of the image for further analysis.

* **SIFT:** Apply SIFT feature detector onto an image to obtain features for object identification. This will be used for identifying crowd per sub-section of an image and assign the confidence level to the sub-section.


**Head Counting:** determines the number of head in an image, this might be the least accurate counting from all three but it is necessary to give an estimate over of the image

**Markov Random Field:** Will be investigated in the future.

