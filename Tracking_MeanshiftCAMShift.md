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
