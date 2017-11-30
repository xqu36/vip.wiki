Overview
This wiki page will focus on the implementation of a adaptive train track detection algorithm that will be able to identify the location of train tracks in a video frame. This algorithm is important for two reasons:

1. it will act as a sanity check to ensure that train tracks exist within the frame and,
2. will be able to add additional information to object detection algorithms, letting those algorithms know that a moving foreground object in the train track region is most likely a train

Although not fully adaptive at the moment, the goal of the algorithm is to ensure that no information regarding the location of either the node in relation the tracks or the tracks in the video frame needs to be previously specified, and that the program will be able to automatically identify the presence and location of the train tracks. The current implementation uses two methods: Inverse Perspective Transform (IPM) and Hough Lines (HL). Both these concepts will be explained below, and their respective implementation within the current algorithm will be specified.

Inverse Perspective Transform (IPM)
IPM is, simply, a geometric transformation that removes the perspective effect of viewing a 3D object and maps the pixels to a 2D plane. The image below shows how remapping a perspective image of a road (where the parallel lines converge in the horizon) results in an image that depicts a rectangular road (where the parallel lines are truly parallel in the resulting image).
![](http://ieeexplore.ieee.org/mediastore/IEEE/content/media/9709/30646/1414393/1414393-fig-5-small.gif)
This can be used for any set of parallel lines.

For most of the research on IPM, the physical properties of the camera, such as the position relative to parallel perspective lines and the angle at which it is facing, need to be known before an IPM can take place. The image below shows the different properties of the orientation of the camera that need to be taken into account.
![](http://ieeexplore.ieee.org/mediastore/IEEE/content/media/9709/30646/1414393/1414393-fig-4-small.gif)
(a) shows the top view, while (b) shows the side view.

However, since we want to make this adaptive, we should not have to worry about these since it will be difficult to scale this algorithm for use on multiple nodes. Luckily, the OpenCV implementation of IPM, called warpPerspective, takes in four input points and maps it to four output points to generate a non-perspective image. The image below shows this working on a Sudoku problem.
![](https://docs.opencv.org/3.1.0/perspective.jpg)

Looking at the above image, we see how the four green points map to the edges of the frame in the second part of the image, and we see how all the lines are perpendicular to each other, without any perspective deformation. We want to see similar results when working on train track frames.

Now, the main focus identify train tracks is to identify the four input points to feed into the warpPerspective function. This is where Hough Lines comes in to picture.

Hough Lines

