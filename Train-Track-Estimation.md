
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
