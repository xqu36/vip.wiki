* [Tracking: Kalman Filter](Tracking_Kalman_Filter)
##Tracking: Kalman Filter (Issue #167)
### Kalman Filter
***
Algorithm that uses a series of measurements observed over time containing  statistical noise to predict future steps.
Common applications of the algorithm include guidance, navigation, and control of vehicles, typically aircraft, as well as trajectory optimization.
Algorithm works in a 2-step process:
* 1. Kalman filter provides a predicted estimate of the next step based on its prior knowledge of the state.
* 2. Once the outcome of the next step is observed, the estimates are updated with the observed outcome.

The 2-step process of the algorithm can be shown in the flow chart below:

![kalman](https://github.gatech.edu/storage/user/3272/files/a294c098-b76b-11e6-830f-0452d1bce237)

Kalman filter provides the solution in solving the problem of tracking a single target. However, when implementing this algorithm for muli-target tracking, we run into the assignment problem.

### Hungarian Algorithm
***
Combinatorial optimization algorithm that solves the asslignment problem in polynomial time using the lowest cost approach.

There are existing working implementation of the algorithm that can be used towards multi-target tracking. 

The time complexity of this algorithm is O(n^3), which is too computationally expensive for our application.

### Tracking and Assignment Scheme
***

* Use Kalman filter as our "tracker" to track the measured target and predict the next step/next location of when the target may be in the following frame.
* Use a combination of shortest distance and closest average angle, calculated from previous measurement, accurately assign the trackers to the measure points.

![foru](https://github.gatech.edu/storage/user/3272/files/c3eb3820-b76c-11e6-8d00-7a6f4d7870af)

* The tracker with the lowest calculated weight will be assigned to the measure point.

This approach will correctly assign the tracker to the detected point when paths cross
![inter](https://github.gatech.edu/storage/user/3272/files/9241e206-b771-11e6-8f71-f46374233e14)

In this example both trackers will be correctly assigned to the corresponding detected points


### Tracking: Kalman Filter Simulation
***
The structure of the tracking feature of the simulation can be translated into the application.

Multi-target tracking requires a Kalman filter per target as well as a way to correctly assign the tracker to it's corresponding target. The tracker and target(measured point) are presented as objects along with attributes that will aid us in providing the correct assignment.

Tracker:
* Kalman Filter
* Average Angle
* Predicted Point
* Assignment Boolean Value

Detected/Measure Point:
* Point
* Assignment Boolean Value
* Size*
* Color*
* Other attributes*

"*" denotes attributes that are not included in the simulation code.

Because we are tracking multiple targets, all the trackers and targets will be kept in their corresponding arrays.

**Assignment Algorithm(In a Nutshell)**:

* For each target/detected point, traverse through all trackers to find an unassigned tracker that provides the minimum weight and assign that tracker to the target.
* If the target has not been assigned after traversing through all the trackers, then create new tracker.
* If the number of trackers is greater than number of targets, remove all unassigned trackers.





## Dense crowd counting (Issues #170)

### Research papers of interest:
***
http://crcv.ucf.edu/projects/crowdCounting/index.php

http://crcv.ucf.edu/papers/cvpr2013/Counting_V3o.pdf

### Methods used but still not suffice:
***
**Face Detection using HAAR Cascade(face_detect.cpp):** Work properly on 7 or fewer people detection, but for large scale it does not work properly for detecting people's faces. It also depends on the direction of the face toward camera, and also need a good training HAAR xml for better detection. This can contribute to Head Counting method.

![frame2](https://github.gatech.edu/storage/user/11408/files/b211824a-b73e-11e6-9f41-bfab4550ed7c)

![frame3](https://github.gatech.edu/storage/user/11408/files/b5917f56-b73e-11e6-986a-6a2140b8a38f)
![frame5](https://github.gatech.edu/storage/user/11408/files/bd917b7a-b73e-11e6-8bb3-ac0735c31699)
![frame11](https://github.gatech.edu/storage/user/11408/files/c3732890-b73e-11e6-9a03-739ee898ad44)

![](http://i58.photobucket.com/albums/g245/traitran/frame2_zpsn1khjbl7.jpg)

![](http://i58.photobucket.com/albums/g245/traitran/frame10_zpsyktjryqy.jpg)

**Sobel filter(sobelFilter.cpp):** Getting the edge of objects in an image by calculating the derivative in the x and y direction (Useful for using parallel with Fourier Analysis see section Fourier Analysis below)

![sobelfiler_result](https://github.gatech.edu/storage/user/11408/files/57f2cee0-b73e-11e6-982f-574cd8006e5e)

**Canny Edge(cannyEdge.cpp):** Detect edges like Sobel Filter using multi-stage algorithm. Can be helpful for Head Counting.

![canny_result](https://github.gatech.edu/storage/user/11408/files/76af59e8-b73e-11e6-8ae3-dee4d4db0ce0)

**Harris Corner(harrisCorner.cpp):** Detect corners or intersection of lines in an image. Can be helpful for Head Counting.

![harriscorner_result](https://github.gatech.edu/storage/user/11408/files/8528bb4a-b73e-11e6-893c-2c058a2c5ab2)


**Frequency of RGB values in a dense crowd image (histColor.cpp):** show the frequency of a color inside an image, particularly in a dense crowd image where color is repetitive (hair colors, shirts, etc.) Can be helpful for Head Counting.

Test image:

![8](https://github.gatech.edu/storage/user/11408/files/8e6f8824-b747-11e6-9c52-099e8dd19ac7)

Result:

![rgbfreq](https://github.gatech.edu/storage/user/11408/files/55838cea-b747-11e6-8a7e-83c7e40d25c6)


Histogram method is particular useful for reprensting data of other methods in the future not only for RGB frequency.


### In progress:
***
### Detection using Fourier Analysis, Head detection and Interest point based counts(fourier_analysis.cpp, sobelFilter.cpp, and all of the files being mentioned above section):
The following image show the process of Dense Crowd Counting procedure (this image is taken from a research paper of interest)

![patchimage](https://github.gatech.edu/storage/user/11408/files/6bb2a06a-b74b-11e6-8655-2ccab3cb79f9)

![vip_track](https://github.gatech.edu/storage/user/11408/files/cb3c47a4-b744-11e6-9c6f-baae94b576ca)

To approach this method, we also split the image into even sub-sections (patches).

**Fourier Analysis:** Apply low pass filter and high pass filter on image to get show the frequency of certain objects. In dense crowd, it is the human body and heads that we are looking at.

This is Fourier Analysis onto a crowd image before applying Sobel filter
![fourier_without_sobel](https://github.gatech.edu/storage/user/11408/files/94caa396-b73f-11e6-8bdd-b248a579a52d)

This is after applying Sobel filter
![sobelfiler_result](https://github.gatech.edu/storage/user/11408/files/c963ba5c-b73f-11e6-8f1a-a3fe7998629f)


The following image is being marked with peaks being detected through the sample image, where the blue dots represent the peaks. There is an error where the peak detection stop at the middle of the image instead of going all the way to the edge of the image.(Still need to be fixed)
![markmaxlocation](https://github.gatech.edu/storage/user/11408/files/0484ec50-b740-11e6-99fd-4694dab5eb46)


**Interest Point Based Counts:** Looking for the confidence level for the existence of crowd and assign it a level of certainty whether the crowd exists in the sub-section.

This is useful for saving computational power and increase the accuracy of dense crowd counting as it throws out the unnecessary computation on the image and reduce errors.

For example, if a sub-part of image does not have crowd then we do not have to compute there and can move on to different part of the image for further analysis.

* **SIFT:** Apply SIFT feature detector onto an image to obtain features for crowd identification. This will be used for identifying crowd per sub-section of an image and assign the confidence level to the sub-section.

SIFT feature onto an image after processed with Fourier Analysis without Sobel filter:
![fourier_sift_no_sobel](https://github.gatech.edu/storage/user/11408/files/5a2dd5d0-b741-11e6-9f19-f7a126b0cfc2)

SIFT feature onto an image after processed with Fourier Analysis with Sobel filter on:
![fourier_sift_with_sobel](https://github.gatech.edu/storage/user/11408/files/60300584-b741-11e6-8bb2-419f5c7c93d2)

* **Calculate confidence level:** an equation will be developed from the above method to estimate the confidence level of crowd identification.

**Head Counting:** determines the number of head/body in an image

* Considering using Face Detection HAAR Cascade.

* Circular object identification using Edge detection,and probably other object identification methods (Corner detection and SIFT).

The final count will be computed from the results of all of above methods (an equation will need to be derived once enough data being collected and processed).

**Markov Random Field:** Final step before producing final count and will be investigated in the future.

**Data Collection:** Extensive amount of data will need to be collected and analyzed after all of the above being implemented. This will contribute to improving the algorithm and methods in the future once being analyzed properly.
* A sample collection of data to be tested on is inside the **Data folder** in crowdcounting

Following is the result/goal that we want to achieve at the end:


![dataexample](https://github.gatech.edu/storage/user/11408/files/6d44cab6-b74b-11e6-8dd7-2bc4030a9afd)


***
***

## Tracking: Meanshift/CAMShift (Issue #168)

**How Meanshift works:**
Let's say you have a set of points. You are given a small window, such a circle or square, and you have to move that window to the area of maximum pixel density. The maximum pixel density is at the area where the maximum number of points reside.

![meanshift_basics](https://github.gatech.edu/storage/user/9632/files/b6fbb05c-b755-11e6-933b-cc7ede1789c2)

In the image above, you start out with the blue circle, which is placed randomly on the screen. The center of the blue circle is marked with a blue rectangle. The green circle, whose center is marked with the green rectangle, illustrates the window with maximum pixel density.

**How do you get to the green circle?** First, you find the centroid of the points inside the blue circle. The centroid in format (x, y) is the mean of all the x-values and the mean of all the y-values. After calculating the centroid, you move the blue circle so that the centroid marks the center of the circle. That completed one iteration. Again, you find the centroid of all the points in the blue circle, and you move the circle accordingly. You do so until the center of the circle and the centroid that you calculate are the same value. That, in essence, is Meanshift.

**Meanshift vs. CAMShift**

![combine_images](https://github.gatech.edu/storage/user/9632/files/085d4554-b757-11e6-8b9b-16210ee7d0d5)

What's the difference between the left and right images?

On the left (Meanshift), the square stays the same size whether the car is close or far away.
On the right, (CAMShift), the square changes as the car gets closer.

CAMShift stands for Continuously Adapted Meanshift. In essence, it's the same as Meanshift, but the size of the window updates based on the subject.

**Implementation:**

I have been successful in implementing both the Meanshift and CAMShift algorithms for faces that take in a video source.

Example of CAMShift:

The mask:
![selection_013](https://github.gatech.edu/storage/user/9632/files/88431462-b75f-11e6-992c-c725e295d2f7)
The back projection:
![selection_014](https://github.gatech.edu/storage/user/9632/files/8d335798-b75f-11e6-839c-c880ab15f5c6)
The final product:
![selection_012](https://github.gatech.edu/storage/user/9632/files/8ae42b3e-b75f-11e6-89fb-91a0c0619120)

**Problems**

* Not successful in detecting all types of faces.
* Only useful for detecting faces that the classifier can easily identify (AKA upclose).
* Multi-face detection is very difficult to implement.

Thus, I decided to take a new approach in detecting objects. Instead of faces, however, I researched into what it took to detect cars.

***
***

## Optical Flow (Issue #197)

### Useful documentation

The OpenCV Library: Computing Optical Flow (http://robots.stanford.edu/cs223b05/notes/CS%20223-B%20T1%20stavens_opencv_optical_flow.pdf)

**What is Optical Flow?**

Optical flow is the pattern of motion of an object between two consecutive frames. Basically, it's the path that an object follows as time goes on. Optical flow is typically measured by vectors that measure the speed and direction of an object. You basically take two frames, and you look at a pixel from the previous frame to see if moved in the next frame. If it did, it must've had some sort of velocity; you illustrate this velocity with a vector at that pixel. 

![optical_flow_basic1](https://github.gatech.edu/storage/user/9632/files/0f41c1f6-b761-11e6-9a07-98516a5919ac)

This is the optical flow vector of a moving object in a video sequence consisting of 5 frames.

***

### Two types of Optical flow

**Sparse Optical flow:**

* Only some pixels from the whole image are processed.
* Much faster than dense optical flow because you only focus on the interesting points.
* However, accuracy is compromised.

Sparse Optical flow implemented with the Lucas-Kanade method:

![selection_003](https://github.gatech.edu/storage/user/9632/files/4adb4a28-b763-11e6-993b-fd7302f8c8b5)

***

**Dense Optical flow:**

* All pixels in an image are processed, and the vectors are plotted grid-wise 
* Slower than sparse optical flow because all pixels are evaluated equally.
* More accurate than sparse optical flow since 100% of the image is covered.
* Because of the grid-like pattern of dense optical flow, it is easier to implement on hardware.

Dense Optical flow implemented with the Farneback method:

![selection_015](https://github.gatech.edu/storage/user/9632/files/9bd27104-b763-11e6-93a4-90700ef19041)

It is apparent, when looking at the two examples of optical flow, that dense optical flow is much more accurate than sparse optical flow. Thus, I feel that dense optical flow, while taking more computing power, is the way to go.

**Okay... but what's the point?**

Optical flow has many uses, including video stabilization, movement tracking, and video compression. For our purposes, optical flow can be quintessential when looking at traffic patterns. In the image above, you can see blue and green vectors. I have categorized the Optical flow vectors by  the four quadrants divided by the x- and y-axes:

![2000px-cartesian-coordinate-system-with-quadrant svg](https://github.gatech.edu/storage/user/9632/files/e86b6572-b766-11e6-8a03-a1df64c5e8fd)

Thus, each Optical flow vector is color-coded based on what quadrant it falls under. This categorization can help determine the flow of traffic for a traffic camera stationed at an intersection. It is almost always the case at a four-way intersection that each of the quadrants correspond with a direction on the road. 
