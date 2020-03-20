 ## Background
Histogram of Oriented Gradients (HOG) is able to be accelerated in hardware. [This paper](http://homepages.ed.ac.uk/cblair2/papers/2014BlairEngD.pdf) goes into more detail, starting at page 96. One of the figures, shown below, shows the various parts of the algorithm, and the different ways it can be implemented.
![](https://i.imgur.com/c58eTsN.png)

Using OpenCL on Vivado HLS allows for code written in C to be compiled down to a hardware module.

## HOG on OpenCL
OpenCV has an implementation of HOG in OpenCL, found [here](https://github.com/opencv/opencv/blob/master/modules/objdetect/src/opencl/objdetect_hog.cl). The code itself is hard to understand, but the bigger problem is that there's no main function to call. Each individual section of HOG is written as a kernel, with the parameters being unclear for each one.

There was very little documentation on how to use Vivado HLS for OpenCL, which lead to many roadblocks. In the end, the OpenCL code compiled, as well as the test bench, but there were a few errors while trying to run it.

## Future Work
There's a lot of work to be done in this area. There's implementations of HOG in OpenCL that can be found, but getting them to actually compile and run can be tricky. There's also limited documentation, so fixing any problems that occur can be challenging.