
### Hough Lines
*** 
Hough transform is a feature extraction technique that allows for extraction of different patterns.

**Procedure**
1. Edge isolation of the image
2. Mapping of edge points
3. Interpreting edges to create infinite lines
4. Convert created infinite lines to finite edges.
![](https://github.gatech.edu/storage/user/3541/files/0a2875a6-251c-11e7-8b60-146c957e3f29)

For the first part of the procedure, we are using Canny edge detection algorithm, which detects edges of objects for a given image, as shown in the example comparison below between the original image, and the canny edge representation. 
![](https://github.gatech.edu/storage/user/3541/files/f083869c-25cd-11e7-9661-168b64821370)

However, when using only canny edge detection, there seems to be too much noise in the data for hough transform to accurately extract lines that might be train tracks as shown in the image below:
![](https://github.gatech.edu/storage/user/3541/files/865657ee-25ce-11e7-8e32-1f5166471d69)

In order to reduce such noise, we apply Gaussian blur to the image as well, and as shown below, the edges become much smoother and therefore results in far better line extraction with hough line extraction.
![](https://github.gatech.edu/storage/user/3541/files/84ab824c-25d4-11e7-890d-1cbabfe7f0dd)

After that, we needed to find specific parameters for our hough transform algorithm, such as number of hough votes, minimum line length, and maximum gap step; and after some experimentation, the values [62,50,32] seemed to work well for all the test images we had, as shown below.

![](https://github.gatech.edu/storage/user/3541/files/8cc5fd30-25d5-11e7-85cc-dcc9b5881a06)

***
**Problems**
* Current approach does not support images taken by high fidelity cameras (regardless of resolution)

**What's next**
* finding a way to group lines together that have similar angles/converge to a single point.
* detect a train when certain amount of lines in the image has been obstructed from the view.


