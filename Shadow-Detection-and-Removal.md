## Shadow Detection and Removal(Issue #283)
***
Shadows are known to interfere in detection algorithm especially when the input to the algorithm has lower resolution since a lot of times the gray shadow region is misclassified as an object due to shape similarities or algorithm implementations. This makes Shadow Detection a very common problem the Computer Vision community and has been attempted by varying methods and procedures.

### Examples of Shadows interfering with accuracy of detection
In the examples below, we can observe that the shadows are sometimes detected as part of the connected component or even as a separate objects. However, once accurately removed the detections become much more precise.

![](https://github.gatech.edu/raw/llerner3/vip/1a2a6e9766dd9f9e138314758b3983d11eee6355/fpga/sw/apps/ev/samples/shadows_interference.png?token=AAAM5OTvQtqCslgSzBYDvjknCY2h6ul5ks5aKTJywA%3D%3D)

(Source: Shadow Detection: A Survey and Comparative Evaluation of Recent Methods, https://arxiv.org/pdf/1304.1233.pdf)

### Methods of Shadow Detection
In this project I looked at multiple ways of detecting shadows in an image using the [Shadow Detection: A Survey and Comparative Evaluation of Recent Methods](https://arxiv.org/pdf/1304.1233.pdf) as a resource. 
There were 5 major methods mentioned in the paper:
* Chromacity - these methods work on the fact that a pixel, when covered by a shadow, loses luminosity, while retaining its chromacity.
* Physical - these methods attempt to use brightness attenuation models learned using Gaussian Mixture Model to identify shadows.
* Geometry - these methods attempt to identify shadow regions in a foreground object using projective geometry.
* Small-Region Texture - these methods attempt to match shadow pixels based on the underlying background texture.
* Large-Region Texture - these methods take advantage of Chromacity removal to produce regions of probable shadow candidates.

### The Procedure
The implementation of the above mentioned algorithms was obtained from packages provided by Jay Danner as well as [L. Sanin Sanderson, C++ source code and grouth truth for shadow detection](http://arma.sourceforge.net/shadows/).
Using Jay Danner's dissertation as a source, we decided to go with the Physical Method since that seemed to be the most robust and produced the best results for varying environmental conditions without any active adaptive parameter adjustments. According to Jay's dissertation, the major parameter that has any significant impact on the shadow detection is coneR1 and changing that dynamically allows the code to be adaptive. In this case, however, we are using the hard-coded optimum value for the coneR1 which seemed to produce the best output for the current sample cases.
The algorithm requires the original frame of the image, the background frame and the foreground objects as inputs and returns the cropped out image of the original image around the foreground object without the shadows around it.
The example below shows a working demo from sample image using my implementation of this package.

* **Shadow Detection -**

Using the provided algorithms and package I was able to write my own method calls to detect the shadows in an image, provided the background extraction of that particular image which can be obtained by using background extractors like MOG or MMM etc. The main code for the detection and classification uses MOG currently, so getting a similar output during integration of this code in the PAC should be fairly easy. Below is the example for the sample frame and the detected shadow that was the output of the physical method. 

Original Image

![](https://github.gatech.edu/raw/llerner3/vip/VIP_Fall2017/fpga/sw/apps/ev/frame.jpg?token=AAAM5JGuu2gXMs7gf6HdqTLyZzaRdlRoks5aKSqtwA%3D%3D)

Initial Shadow Detection

![](https://github.gatech.edu/raw/llerner3/vip/1a2a6e9766dd9f9e138314758b3983d11eee6355/fpga/sw/apps/ev/samples/Sample_detection_physical.png?token=AAAM5GDkZ_iwJDD1b91h-X_jfjWAZ9Dbks5aKTHbwA%3D%3D)

* **Shadow Removal -**

The main goal of this semester was to finalize and algorithm and get a working demo for the shadow detection. Since that was completed earlier than expected, I moved on to further work and starting figuring out the ways the shadow could be removed from the image, this largely depends on how the main code takes in the input to the classification algorithm. After going through the code, this way of returning the said input was decided upon. We are providing a cut out of the original frame around the object instead of the foreground mask itself but these two are very easily interchangeable from within the code. The example images below are extracted from the sample frame using the foreground detection with/without shadow detection as a bit mask. 

Input to the classifier algorithm without shadow removal

![](https://github.gatech.edu/raw/llerner3/vip/VIP_Fall2017/fpga/sw/apps/ev/output_without_rem.jpg?token=AAAM5Fwo9-r9tVmqTnrjJ0vBinzc8ib4ks5aKSfdwA%3D%3D)

Input to the classifier algorithm with shadow removal

![](https://github.gatech.edu/raw/llerner3/vip/VIP_Fall2017/fpga/sw/apps/ev/output.jpg?token=AAAM5K6OvDLw1DdmI0VEowUYr4t5geAoks5aKSgxwA%3D%3D)

As can be seen in the example, the shadow region around the object has been significantly reduced but it hasn't completely gone and that is because of the salt and pepper noise around the edges which could be reduced even further using the erode-dilate-erode schema as a future experiment and this should have an effect on the classification algorithm's accuracy as well.

### Future Work
- The current implementation of the algorithm is not adaptive to environment changes. This can be implemented in future and will also allow us to compare the outputs of hard-coded hyper-parameters with the dynamically changing hyper-parameters.
- Get rid of the noise around the detected shadow for an even perfect object detection and segmentation.
- The implementation currently is working on the Sample images and uses pre-computed foreground and background frames. To integrate this implementation to the main code base for EV, the input to the current classification algorithm needs to be simply piped through this API method and provide the output of that to the classification algorithm. I tried integrating the shadow removal package in the main code base but faced some dependency linking issues. Apart from the integration part, the functionality is completed and the project in whole is almost complete. Will have leave the integration into the main code-base as future work.

