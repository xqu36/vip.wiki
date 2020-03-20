# Determining Which Portions to Accelerate #
## Issue \#181 Dynamic Code Analysis of HoG 
The first step for hardware acceleration is a thorough analysis of your algorithm. The following is a breakdown of the Histogram of Oriented Gradients algorithm and how we decided which portions to accelerate. This algorithm is one of the standard object detection techniques. For a (very long) more in depth description, please refer to [this paper](http://homepages.ed.ac.uk/cblair2/papers/2014BlairEngD.pdf), in particular section 5.
### Components of HoG
![stages](images/EV/HoG algorithm stages.png)
This image breaks down the steps of the HoG algorithm into three separate stages, pixel, feature, and object, depending on what the algorithm is operating on. The abstraction increases with each stage. 
### Time Consumption of Each Component
![pieChart](images/EV/HoG_timeConsumption_pieChart.png)
The biggest bottleneck lies with computing the block histograms, followed by running the Linear Support Vector Machine, then computing the various gradients. Despite taking up the least amount of time of the three, the gradient portion is the first to run on each of our image frames. Because of this, it's the easiest place to start seeing as we wouldn't have to worry about how to transfer partially processed images from the processor to the fabric then back to the processor.
### Sobel Filtering
A sobel filter computes gradients in a particular direction to detect edges. This is done with a sliding window mechanism, in this case a 3X3 matrix. In short, if the product of this 3X3 matrix and a portion of our image is a non-zero value, then we've found an edge. The following two images show the 3X3 matrices needed for edge detection in the X and Y direction and the result of an image that has gone through the filter.
[[images/EV/sobel_filter_XY.png]]
[[images/EV/edge_detection.png]]

# Creating a Custom Hardware Block #
## Starting With Vivado HLS ##
High-Level Synthesis is a method through which code, in this case C code, can be synthesized down into a hardware block much like code written in verilog and VHDL. This makes it easier for developers to prototype their own custom hardware in fewer lines of code. To run Vivado HLS type in the following two lines in a terminal:

    setup_xilinx
    vivado_hls

Often times, there are sample apps in the Xilinx documentation that can be used as a place to start instead of writing everything from scratch. [XAPP890](https://www.xilinx.com/support/documentation/application_notes/xapp890-zynq-sobel-vivado-hls.pdf) was used as starter code for this particular custom block. The PDF that is linked goes through how to create a new HLS project, synthesize the code into an IP core and export it for use in Vivado, and how to create a linux driver to go with the IP Core. You can test your block right in HLS with a test bench which is already setup for you in this XAPP.
[[images/EV/sobel.jpg]]
A few things to note, however, is that this starter code assumes the usage of a few ip cores in the TRD pipeline, most notable a VDMA core. Currently, we do not have a functioning VDMA core implemented.

## Issue \#206 and Future Work ##
In it's current state, the custom sobel filter block we've created accelerates the gradient computation. However, the input and output AXI Streams are not setup to be used with the DMA plus FIFO structure that we have implemented. Because of the way the data is expected by the block, the entire image needs to be passed in along with info about the dimensions of the image. This cannot be done with our current structure without intense modification to how out data is passed around. In addition to the HLS IP core, a linux module called ezdma and a peta-linux app called ezdma_speed_test were created to test the functionality of our setup. It is not our intention to use these but they will remain in the repo for future reference.
