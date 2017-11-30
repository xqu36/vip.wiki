Overview
This wiki page will focus on the implementation of a adaptive train track detection algorithm that will be able to identify the location of train tracks in a video frame. This algorithm is important for two reasons:

1. it will act as a sanity check to ensure that train tracks exist within the frame and,
2. will be able to add additional information to object detection algorithms, letting those algorithms know that a moving foreground object in the train track region is most likely a train

Although not fully adaptive at the moment, the goal of the algorithm is to ensure that no information regarding the location of either the node in relation the tracks or the tracks in the video frame needs to be previously specified, and that the program will be able to automatically identify the presence and location of the train tracks. The current implementation uses two methods: Inverse Perspective Transform (IPM) and Hough Lines (HL). Both these concepts will be explained below, and their respective implementation within the current algorithm will be specified.

Inverse Perspective Transform (IPM)
IPM is, simply, a geometric transformation that removes the perspective effect of viewing a 3D object and maps the pixels to a 2D plane.
![](http://ieeexplore.ieee.org/mediastore/IEEE/content/media/9709/30646/1414393/1414393-fig-5-small.gif)