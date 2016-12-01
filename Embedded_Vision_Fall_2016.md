* [Tracking: Kalman Filter](Tracking_Kalman_Filter)
* [[Tracking: Meanshift/CAMShift](Tracking_Meanshift/CAMShift)
* [Dense Crowd Counting](Dense_Crowd_Counting)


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
