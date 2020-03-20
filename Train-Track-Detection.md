# Overview
This wiki page will focus on the implementation of a adaptive train track detection algorithm that will be able to identify the location of train tracks in a video frame. This algorithm is important for two reasons:

1. it will act as a sanity check to ensure that train tracks exist within the frame and,
2. will be able to add additional information to object detection algorithms, letting those algorithms know that a moving foreground object in the train track region is most likely a train

Although not fully adaptive at the moment, the goal of the algorithm is to ensure that no information regarding the location of either the node in relation the tracks or the tracks in the video frame needs to be previously specified, and that the program will be able to automatically identify the presence and location of the train tracks. The current implementation uses two methods: Inverse Perspective Transform (IPM) and Hough Lines (HL). Both these concepts will be explained below, and their respective implementation within the current algorithm will be specified.

# Inverse Perspective Transform (IPM)
## Theory
IPM is, simply, a geometric transformation that removes the perspective effect of viewing a 3D object and maps the pixels to a 2D plane. The image below shows how remapping a perspective image of a road (where the parallel lines converge in the horizon) results in an image that depicts a rectangular road (where the parallel lines are truly parallel in the resulting image).
![](https://github.gatech.edu/storage/user/6204/files/6035187c-d936-11e7-9800-5e2aa17ca251)

This can be used for any set of parallel lines.

For most of the research on IPM, the physical properties of the camera, such as the position relative to parallel perspective lines and the angle at which it is facing, need to be known before an IPM can take place. The image below shows the different properties of the orientation of the camera that need to be taken into account.
![](https://github.gatech.edu/storage/user/6204/files/7ea74456-d936-11e7-908e-4655bf89d594)

(a) shows the top view, while (b) shows the side view.

However, since we want to make this adaptive, we should not have to worry about these since it will be difficult to scale this algorithm for use on multiple nodes.

## Implementation
Luckily, the OpenCV implementation of IPM, called warpPerspective, takes in four input points and maps it to four output points to generate a non-perspective image. The image below shows this working on a Sudoku problem.

![](https://docs.opencv.org/3.1.0/perspective.jpg)

Looking at the above image, we see how the four green points map to the edges of the frame in the second part of the image, and we see how all the lines are perpendicular to each other, without any perspective deformation. We want to see similar results when working on train track frames.

The specific implementation takes a bit more steps than just putting in four input and output points:
1. we identify the four input points and the four output points
2. we use a function called getPerspectiveTransform that takes in the points as arrays and generates a 3x3 transform matrix that represents the mapping from input to output points
3. we use the warpPerspective function with the input and output images, and the 3x3 kernel generated in the previous step to generate a warped image. The image is generated based on this formula:
![](https://docs.opencv.org/2.4/_images/math/fa7e99ae84a2294284e680e2d4c4011121be6492.png)

Now, the main focus identify train tracks is to identify the four input points to feed into the warpPerspective function. This is where Hough Lines comes in to picture.

# Hough Lines (HL)
## Theory
HL is an algorithm that identifies straight lines within an image. The general algorithm works as follows:
1. Identify a point in an image
2. Convert a Cartesian point to a Polar point, by identifying the corresponding radius and angle values

![](https://docs.opencv.org/2.4/_images/Hough_Lines_Tutorial_Theory_0.jpg)

(the image shows how the values are calculated based on a point on the red line)

3. Plot the Cartesian Point on a Polar coordinate system (each point in the Cartesian plane represents a sinusoid based on the formula:
![](https://docs.opencv.org/2.4/_images/math/5737d1f1e2399ff0b7a7fead452cca3e51d6f13c.png)

![](https://docs.opencv.org/2.4/_images/Hough_Lines_Tutorial_Theory_1.jpg)

This is the sinusoid represented by the point identified in step 1

4. Repeat these steps for all the points in an image

![](https://docs.opencv.org/2.4/_images/Hough_Lines_Tutorial_Theory_2.jpg)

5. Find the intersections int he Polar plane. These represent lines in the Cartesian plane.

## Implementation
In order to get the line outputs, we must first format the image to ensure that the edges can be found. This is the simplified process of identifying the straight lines in an image:
1. convert image to grey-scale
2. apply Canny edge detector on the grey-scale image. Canny edge detector will identify the edges of an image using a filter convoluted against the whole image.
3. run the HL function from OpenCV on the Canny edge detector output
4. (optional) overlay the lines on the Canny or original image

There are two implementations of HL in OpenCV:
* normal HL - this is slightly inefficient and generates lines (without endpoints)
* probabilistic HL - this is more efficient and generates line segments

For the current implementation, we used the probabilistic function, allowing us to get the end points and identify the four input points easily.

# Putting IPM and HL Together
The overall process would go something like this:
1. Run HL to identify the four points we need
2. Run IPM using those four points to generate an inverse perspective image
3. Run HL again to ensure that the lines are parallel (will act as a check on the correct execution of the previous two steps).

# Issues
## Too Much Noise for Hough Lines
When running HL on high-quality or noisy images, several hundred, and even thousands, of lines were identified. This proved to be unusable for generating the four points.

![](https://github.gatech.edu/storage/user/6204/files/e0b5c66e-d935-11e7-96aa-29e49a8de9ce)

### Solution
To solve this issue, the parameters of the HL function need to be altered. By setting higher thresholds, such as having a line only be drawn if the line length is equal to 3/4 of the image length, helped bring the number of lines down to less than 10, which was much more manageable in terms of the next steps.

## Lines Did Not Reach End of Frame (in Progress)
Since we knew the tracks were going to go across the length of the image (Something like the image below), we knew that we could find the intersection of the lines and the edge of the frame to identify the 4 points. However not all the lines reached the ends.

![](https://upload.wikimedia.org/wikipedia/commons/8/8b/Toyohashi_Station_001.JPG)

![](https://github.gatech.edu/storage/user/6204/files/d805b042-d935-11e7-9bfd-a8a4e6839dd4)

(Top) original image used to test algorithm, and (bottom) output image showing how the single line does not fully extend to the right edge of the frame.

### Solutions
One solution to this, assuming one set of intersection points could be determined (set means one point on the top and the bottom lines), is to extrapolate the other two points based on the slope of the top and bottom line. However, getting one point on a line proved to be difficult. The other method, that has yet to be implemented, is, essentially, narrowing the frame and finding the intersection like that.

More issues arise from finding an intersection between two lines. The main issue is finding intersecting lines with the current HL algorithm is that all the in between lines need to be determined (only the end points are given). Additionally, we decide the interval between these inner points, so it is possible that points will not exactly match up, thus we need to code some margin of error. On top of all of that, the intersecting line algorithm becomes more computationally expensive as more lines need to be tested.

As a result, a more crafty way has to be devised to figure out a solution to this issue

# Results
Although the current algorithm cannot identify the four points, and thus has not completed the first step, it has made significant strides in getting a clearer HL output. Accurate implementation of HL will help both step one and three, and will ensure the completion of this task.

Below is an image of the final output of the HL algorithm using the sample train track shown above.
![](https://github.gatech.edu/storage/user/6204/files/d1546590-d935-11e7-8a1f-25366c0613e0)

# Future Work
In addition to finishing up the implementation of the steps outlined above, there are some conceptual ideas on how to make the code more adaptive for difference orientations of train tracks and different scenes.

One way way is to develop an iterative process of manipulating HL parameters based on the number of lines outputted. For example, if 1000 lines were outputted, the parameters would effectively increase the threshold, and decrease the number of lines. The program would continue this process until an ideal number of lines was found.

# Sources
IPM images: http://ieeexplore.ieee.org/document/1414393/?reload=true

HL images: https://docs.opencv.org/2.4/doc/tutorials/imgproc/imgtrans/hough_lines/hough_lines.html

Various formulas: OpenCV

Other Images generated by Rishab Mokkapati's algorithm