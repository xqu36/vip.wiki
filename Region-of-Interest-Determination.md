# Objective
The main objective of this semester was develop a simple method of identifying the train tracks and determining a region of interest to narrow down the scope of any additional train detection and characterization algorithms. This is building on previous work by Rishab Mokkapati on the train detection algorithm, linked below:

[Rishab's Train Track Detection](https://github.gatech.edu/llerner3/vip/wiki/Train-Track-Detection)

This semester focused on identifying the four points needed to run warpPerspective, the first, and most important step in the process developed in the above wiki page. This was important step since it would dictate what the region any additional analytical or characterization algorithms would use to conduct their tasks. As a result, this took the whole semester, since a proper algorithm had to be decided to ensure that the region was not too large which would defeat the purpose of narrowing down the selected region, or too narrow, which would provide no useful data.

Below, I will discuss the different approaches I came up with, with the guidance of Andrew and Dr. Wills, I discuss the advantages and disadvantages of each. To conclude, I will provide my choice, with some design considerations I made, as well as a few demo images.

# Approaches
I worked on 4 main approaches for this semester: Convex Hull, Grouped Line, Inter-Line Slopes, and Longest Line. Each had some advantages, which is what drew me to they idea, but eventually, the disadvantages of the first three made me move on to another idea. Below, I will detail the ideas behind it, and discuss the pros and cons of the ideas.

## Convex Hull
This was an idea that I had approached early on in my work on train track detection. The essence of this idea is simple: imagine a wooden board with nails randomly nailed into the board. Then take a rubber band and wrap it over the whole group of nails. The band will only touch the outermost nails. Convex hull works in a similar way.

![](https://www.codeproject.com/KB/recipes/ConvexHull/CH.jpg)

### Advantages
* Implementation relatively straightforward, considering analogy given above
* Could reduce need for extensive testing of adaptive Hough Lines implementation since it could ignore most extraneous lines

### Disadvantages
* Convex Hull does not work in the way the analogy was presented
* Uses contours to identify the contours of an image, rather than points
* Complicated implementation in general

### Verdict
The Convex Hull implementation was too complicated to continue working on, and it may be too expensive for an embedded system, so I moved on to another implementation

## Grouped Lines
The idea of this implementation was to come up with a set of grouped lines, and then identify which set of grouped lines contained the most number of lines

![](https://github.gatech.edu/storage/user/6204/files/e0e26d88-4378-11e8-941e-ef1345013e49)

### Advantages
* Based on other methods of identifying lines and circles that use voting-based algorithms

### Disadvantages
* Very complicated
* Would probably require considerable memory to store the grouped lines and keep track of votes to them
* Disproportionate weight on the first line sampled, which could affect the efficacy of the algorithm

### Verdict
This was a very good idea, but the biggest issue was making sure that the first line checked did not have more power over the final group line than the last one checked (i.e. giving each line equal voting power). As a result, we moved on to another method to act as a check for grouped lines.

## Inter-Line Slopes
To alleviate the issue of the first line having too much weight in deciding the position of the grouped line, Andrew and I came up with the inter-line slope method. Basically, we would not only find the slopes of the lines themselves, but also find the slopes of the invisible lines connecting the endpoint of one line to the startpoint of another.

![](https://github.gatech.edu/storage/user/6204/files/e1073dd4-4378-11e8-8491-5513942d45bd)

### Advantages
* In theory, this would be helpful for ensuring all the lines were in the same region of the grouped line

### Disadvantages
* The theory could not be realized easily
* Lines were not sorted
* Multiple lines that were stacked vertically on top of each other, so we could not use it to "connect" the small lines across the screen
* Even if each slope abided by the threshold of the grouped line, we could see something a stepwise function that would get the line out of the grouped line region, gradually (not that big of an issue if you classified interline and intraline slopes differently

![](https://github.gatech.edu/storage/user/6204/files/e123ac80-4378-11e8-9563-c142100154e7)

### Verdict
Since a lot of demo runs showed that lines were placed vertically, and that we could not sort lines effectively, I eventually scrapped this idea, and moved on the the last idea

## Longest Line
This is a very basic idea, that can be made more complex if needed. The basic premise is that the distances of the lines are determined, and the two leftmost and right most points are found along the longest lines (greater than 50% of the lines). Additionally, I added the check of ensuring the points determined are a set distance away from each other. The biggest caveat with this idea is that it can be made more complex by adding more checks. Unlike the other ideas, there is nothing geometrically that is occurring in the baseline implementation; the only geometry that is occurring is checking how long each line is and the slope.

![](https://github.gatech.edu/storage/user/6204/files/e13a3978-4378-11e8-8b38-8b9303a7883e)

### Advantages
* Simple implementation that will work for HLS
* Expandable to include more checks
* Very inexpensive

### Disadvantages
* Can be slightly inaccurate, depending on how the rightmost points are determined (either based on lines leftmost points were on or independently)
* Can be made to be too complex, if not careful with additional checks

### Verdict
Given that this an ongoing project on an embedded system, this has the least detrimental trade-offs, and it can be adapted and evolved for future features.

# Longest Line Approach
I focused on the final approach in the last few weeks of the semester. I developed an idea of how to implement the steps, and I have listed it below:

1. Calculate squared lengths of lines and store in vector
2. Calculate basic statistics of the lengths of lines, so we can identify what lines can be considered "long". For this, I used a simple average to discover if a line was relatively long.
3. Find the leftmost point through an iterative algorithm and check if the point lies on one of the longer set of lines, if not, choose next leftmost point
4. Repeat step 3 to find second leftmost point. Check that the point is a set distance away from the first point
5. Repeat steps 3 and 4 to find the two rightmost points in the same way the leftmost points are found
6. Run warpPerspective algorithm (not currently implemented)

Before running this, I prepared the image by blurring, eroding, and finally running Canny edge detector.

This is the image I ran it on:
![](https://github.gatech.edu/storage/user/6204/files/fd4c62bc-43dc-11e8-8033-21bd1a383b90)

After blurring it:
![](https://github.gatech.edu/storage/user/6204/files/3efc2120-43dd-11e8-98c0-6878313a362c)

After eroding it:
![](https://github.gatech.edu/storage/user/6204/files/3f5d388e-43dd-11e8-94ac-53a51b88d09d)

After Canny Edge Detector:
![](https://github.gatech.edu/storage/user/6204/files/3f167674-43dd-11e8-9527-1cd947f4a727)

And these are the final results I got. The green lines indicate the lines on which the minimum points were identified, and the blue lines are the lines on which the maximum points were identified:
![](https://github.gatech.edu/storage/user/6204/files/3f7d4d72-43dd-11e8-95cb-7bd817da98f8)

# Next Steps
There are multiple ways in which to adapt the preexisting Longest Line implementation to make it fit most needs.
* Intersection Threshold: This is a Hough Lines parameter that is used to decrease the number of lines detected by the algorithm
* Minimum Line Length: This is the number of points required to be considered a line (and therefore drawn)
* Maximum Line Gap: This is the maximum distance between two points to be considered part of the same line
* Blurring Size: The current implementation uses Gaussian blurring. This can be manipulated using a different size parameter, to change how much the image is blurred.
* Erosion size: Changing this would change how big the eroded blob are. This , as well as the blurring parameters, need to be tweaked carefully, since they could remove the lines of interest along with the random noise lines we wish to remove.
* Canny: The Canny function also has parameters that can be manipulated, but I have left these constant through testing of different parameters.
* Longest Line Threshold: At the moment, the algorithm takes a simple average of the squared distances, but with more statistics involved, we can try to narrow down the lines to the upper quartile
* Inter-Point Distance: this is the distance between the two points on either side. If they points were too close together, they may for a small sliver of the frame, and show no useful information

We can group the above parameters as image manipulators (blurring, eroding, and Canny), line manipulators (the first three which represent the Hough Line parameters), and the line selectors (which are the last two parameters, specific to this ROI algorithm). Given these groupings, we can determine which parameters need to be changed to correct any errors. For example, if the image is very high quality, we may get additional lines due to the hard edges in the image. We can fix this by changing blurring and eroding parameters to remove some of the finer details, and decrease the sensitivity of the Canny Edge Detector. If we are seeing multiple broken lines along the same ground truth line in an image, we can change the line manipulator parameters to ensure that the smaller lines make one big line (increase the max gap). If we see that shorter lines are being chosen as the min or max points, then we can increase the Longest Line Threshold. Or if we see that the two points are too close together, we can increase the Inter-Point Distance required. We could also add a maximum Inter-Point Distance (not currently implemented) so that we do not chose two points that are incredibly far away.

There is obviously a lot that can be manipulated. In the past, I manipulated some Hough Lines parameters, and would change the last two thresholds. However, this may not work for every situation. So using the above guidelines and groupings will help make the algorithm more adaptive. Some possible considerations is to see the resolution of the image, the size of the frame, the number of initial hough lines (and we can iteratively manipulate Hough parameters to reduce the number of lines), or some other parameter to provide a starting point for adapting parameters to fit the location the node is deployed at.

# Move into Hardware
One task that I was not able to complete this semester was moving this code into hardware. Although I was not able to convert the C++ code to HLS, I was able to keep the function available on HLS in mind so that next semester, this task can be done relatively easily.