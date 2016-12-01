#Determining Which Portions to Accelerate#
##Issue 181 Dynamic Code Analysis of HoG#
The first step for hardware acceleration is a thorough analysis of your algorithm. The following is a breakdown of the Histogram of Oriented Gradients algorithm and how we decided which portions to accelerate. This algorithm is one of the standard object detection techniques. For a (very long) more in depth description, please refer to [this paper](http://homepages.ed.ac.uk/cblair2/papers/2014BlairEngD.pdf), in particular section 5.
###Components of HoG#
![stages](images/EV/HoG algorithm stages.png)
This image breaks down the steps of the HoG algorithm into three separate stages, pixel, feature, and object, depending on what the algorithm is operating on. The abstraction increases with each stage. 
###Time Consumption of Each Component#
![pieChart](images/EV/HoG_timeConsumption_pieChart.png)
The biggest bottleneck lies with computing the block histograms, followed by running the Linear Support Vector Machine, then computing the various gradients. Despite taking up the least amount of time of the three, the gradient portion is the first to run on each of our image frames. Because of this, it's the easiest place to start seeing as we wouldn't have to worry about how to transfer partially processed images from the processor to the fabric then back to the processor.

#Creating a Custom Hardware Block#
##Vivado HLS##
High-Level Synthesis is a method through which code, in this case C code, can be used synthesized down into a hardware block much like code written in verilog and VHDL. This makes it easier for developers to prototype their own custom hardware in fewer lines of code. To run Vivado HLS type in the following two lines in a terminal:
    `setup_xilinx`
    `vivado_hls`

Often times, there 
