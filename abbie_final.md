# Multimodal Mean Background Subtraction



### Overview
*****

This semester, work on background subtraction was focused on creating an IP block that could be exported and inserted into the larger camera input processing framework that will eventually be used to detect trains for the City of Decatur.
About this MMM Background Subtraction Algorithm

Background subtraction algorithms are often used to detect moving objects in series of images. They do so by comparing a given frame to a constructed model of the background and determining whether the computer is “seeing” something that fits the model. If a pixel does not fit the background model, then it is not considered to be background, and it is not subtracted. Application of this algorithm over a series of frames results in the subtraction of all but moving and new objects because the pixels they inhabit do not match the established background model.

<img src="images/subtract.png" width=600>

The multimodal mean (MMM) background subtraction algorithm stores several modes (colors that appear frequently) per pixel, and in some implementations uses standard deviations from the mean to determine whether a color is the same as one of the modes. Our implementation uses a simple integer range above or beneath established modes to count the number of times a color has been in a pixel. This count is important because it must be above a certain threshold (in our case 5) for the color to be established as background. If it is not established as background, then it is in danger of being overwritten by a new color that may enter the pixel. To address the case in which an object, such as a parked car, is background then exits the frame, we have implemented a decimation function that halves the counts for each mode saved in a cell’s array on set intervals. This function ensures that if a color is no longer being seen by a pixel, it’s count will eventually drop below the threshold. It will no longer be considered background and will be overwritten by the next new color.

Another key component of this implementation of an MMM BS algorithm is the lack of dynamic memory allocation. FPGAs have limited computational resources and can not support dynamic memory allocation. Any data structures in this MMM must be allocated a fixed amount of memory before runtime. Therefore, all arrays in mmm.cpp had to be of a fixed size and could not be initialized with any variables. This required some minor reworking of the original version of the algorithm.


### From .cpp to IP
*****

Converting this MMM BS algorithm from its original form into a fully synthesized IP block with all desired features was a complex process, further convoluted by the fact that I began this work as a novice programmer. The first step was understanding the MMM algorithm in the form it was given to me and commenting it for legibility. Next, I had to figure out how to write a decimation function that could be called after an interval of frames to cull obsolete colors from storage. The finished function is included in the snippet below.

bool pixel:: decimateCells(int &decCount){
        int i = 0;
        bool decimated = false;
        if (decCount%8 == 0) {

                while  (cellarray[i].occupied) {
                        if (cellarray[i].counter >= Cth){
                                cellarray[i].counter = cellarray[i].counter >> 1;
                                decimated = true;
                        }
                        i++;
                }
        }
        decCount++;
        return decimated;
}

With decimation in place, the next hurdle was modularizing the algorithm so that it could be run with a single function call per frame. That required altering the inputs and learning a lot about pointers, a concept unfamiliar to me. When the modularized algorithm worked, the next step was to synthesize it in Vivado HLS.

See [How to Synthesize a Project in Vivado HLS](https://github.gatech.edu/llerner3/vip/wiki/How-Synthesize-a-Project-in-Vivado-HLS)

Once mmm.cpp was fully synthesized, I created a basic test bench using a portion of the old main.cpp file to test this version of the algorithm. I then discovered a dependency issue. Both mmm.cpp and main.cpp included main.h, and while this was not an issue running the algorithm from the command line, it produced double declaration errors in Vivado HLS and prevented a successful c simulation. I removed all references to main.h from main.cpp and was able to successfully complete both software and hardware simulations after some minor debugging that had to do with indexing.

Finally, I was able to export an IP block that can be used in a Vivado project and integrated into the larger train detection system.

<img src="images/exportedblock.png" width=400>

### Next Steps
*******

Although I was able to successfully export an IP block, there is a flaw in the algorithm that prevents it from being used in hardware as it is. Background subtraction is computationally expensive, and this implementation of MMM BS uses far too much BRAM to work on an FPGA, currently around 425% of what the hardware can actually handle.  
  	
I attempted some minor modifications, but these had little effect on the BRAM utilization. A more fundamental reworking of the algorithm will be necessary to make it compatible with the capabilities of an FPGA. My suspicion is that alterations in the Pixel struct as well as the updatecell function will go a long way in reducing the memory utilization.       


### AXI Conversion
******

Converting the input arrays into AXI-streams was one way I tried to minimize the amount of BRAM used by the MMM algorithm. Unfortunately, converting inputs to AXI-streams required changing the way that inputs were treated in order to allow the stream to flow.  It was necessary to add three new outputs and to create new arrays within the function. This actually increased the amount of BRAM used, but is ultimately desirable because it makes the IP block compatible with the larger system.

<img src="images/util1.png" width=300> <img src="images/util2.png" width=300> 