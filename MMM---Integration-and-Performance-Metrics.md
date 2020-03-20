# Implementation
Integrated MMM into segmentation, had it compile and run in configlab2. Both MMM and MoG can be run at the same time.
## Comparison of background subtraction in video
To compare if MMM and MoG detected the same foreground objects, made the following modifications:

•	Removed processing of predominance map and background frame from MMM.

•	MMM background detection changed to display all foreground objects as pure white and the background as black, same as MoG.

•	Removed shadow removal and erosion/dilation from MoG, as MMM does not do these.

This ensured that the feed shown from MMM and MoG were only doing background detection, to be able to make a fairer comparison between the two.

To compare actual foreground object detection, made a new feed show the XOR (XOR shows white when pixels are different) of MMM and MoG video feeds. This is so that differences between the two could be easily detected. Tested on several videos, some have a lot of noise due to lower quality of the video. All major foreground objects were successfully detected by both algorithms.

Left to right: MMM, XOR, MoG.
![](https://github.gatech.edu/storage/user/10792/files/791e55c6-25de-11e7-88bc-5e44d840a7e3)
# Performance Metrics
## Comparison of efficiency of each software

Next step was to compare how MMM and MoG ran on configlab2 relative to each other, to see if MMM is faster in terms of processing time. For this, timed (in clock ticks) background calculations for both MMM and MoG and extracted these and plotted them against each other. These tests were done on different video running for exactly one loop.
![](https://github.gatech.edu/storage/user/10792/files/7bb72362-25de-11e7-8e5e-299ad93f3f9e)

Results showed that the average frame (one without a noticeable spike) would processed by MMM ~15-20% faster.  
There was an issue found where MMM would shoot up for the last several frames of a video (as can be seen in the above plot), independent of video running time, which would bring the average of MMM up slightly above MOG by ~5%.  Two major differences in processing time were that MMM sometimes shoots up on a certain frame that MoG doesn’t, while the reverse happens more less often. Also, the MMM average increasing to about two to three times the processing time for the last ~15 frames of any given video.

MMM increasing threefold near the end of the video was most likely a problem with the encoding of the video, as this stopped happening when videos were concatenated with themselves. This meant that this is likely something that would not be a problem with a live video feed. An example of Spring High Angle 5 concatenated twice:
![](https://github.gatech.edu/storage/user/10792/files/7e2c0a22-25de-11e7-9ca4-e8428e28e11c) 

Further testing is needed on an actual box with a live feed to determine if MMM spikes up for extended periods of time.
Further testing was done with concatenated videos to try to determine a likely cause for the spikes in MMM. Testing after this was done with concatenated videos. What I found next was that the smaller spikes on a video were not consistent. This suggest that the spikes may not stem from the video itself or something that has to do with background detection. Further testing on an actual box will be needed to determine the cause of these spikes in MMM and MoG.

Testing was also done to determine if there was a correlation between the spikes in MMM and the number of cells added per frame. From the graph below we can see that there is no real correlation between number of cells added/total number of cells per frame and the processing time for MMM, which suggests that this is not the leading factor for the spikes.
In the graph below the yellow line shows the number of cells added in total per reading, while the grey line (right y-axis) shows total number of cells. Note: Left y-axis is shared by MMM & MoG using clock ticks and the yellow line using cell difference. This was done for convenience.
![](https://github.gatech.edu/storage/user/10792/files/9e4f91c0-25de-11e7-9cc7-52176f6c1905)
 
One last test was done to show how decimation of cells impacted MMM processing time:
![](https://github.gatech.edu/storage/user/10792/files/a09d7d7a-25de-11e7-8ce5-5c8cb2d6fb06)
No real correlation can be observed.

# Future Work
Further testing is required to determine the cause of spikes in MMM processing time. If the cause of these spikes can be determined, then improvements can be made to MMM algorithm to make it more effective.
