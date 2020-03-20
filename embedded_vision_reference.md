## Embedded Vision Reference

### Embedded Design
---
#### **General Reference**
* [xapp1167 - Accelerating OpenCV Applications with Zynq-7000 All Programmable SoC using Vivado HLS Video Libraries](doc/embedded_vision/xapp1167.pdf)
* [xapp890 - Sobel Filter Implementation Using the Vivado HLS Tool](doc/embedded_vision/xapp890.pdf)

#### **Video IP Reference**
* [pg020 - AXI Video Direct Memory Access](doc/embedded_vision/pg020.pdf)
* [xapp742 - AXI VDMA Reference Design](doc/embedded_vision/xapp742-axi-vdma-reference-design.pdf)
* [xapp792 - Designing High Performance Video Systems (2012)](doc/embedded_vision/xapp792-high-performance-video-zynq.pdf)
* [xapp793 - Memory Structures For Video Processing in Vivado HLS](doc/embedded_vision/xapp793-memory-structures-video-vivado-hls.pdf)
* [xapp1205 - Designing High Performance Video Systems (2014)](doc/embedded_vision/xapp1205-high-performance-video-zynq.pdf)
* [Xilinx Embedded Vision Portal](http://www.embedded-vision.com/platinum-members/xilinx/overview?page=1)

### Computer Vision
---
##### **Background Modeling (Foreground Extraction)**
* [Wallflower: Principles and Practice of Background Maintenance](doc/embedded_vision/Toyama99.pdf)

    *Wallflower benchmarks present key challenges in background modeling.
    [Wallflower benchmark images](http://research.microsoft.com/~jckrumm/WallFlower/TestImages.htm)*

> Kentaro Toyama, John Krumm, Barry Brumitt, Brian Meyers, "Wallflower: Principles and Practice of Background Maintenance", Seventh International Conference on Computer Vision, September 1999, Kerkyra, Greece, pp. 255-261, IEEE Computer Society Press.

* [Robust techniques for background subtraction in urban traffic video](doc/embedded_vision/Cheung04.pdf)

    *Overview of several common techniques. Great examples of "ghosts" (false foreground that is detected when a stationary object moves and the revealed background is seen as new foreground).*

> Cheung, S. and Kamath, C. "Robust techniques for background subtraction in urban traffic video," Video Communications and Image Processing, Volume 5308, pp. 881-892, SPIE Electronic Imaging, San Jose, January 2004.

* [Learning Patterns of Activity Using Real-Time Tracking](doc/embedded_vision/Stauffer00.pdf)

    *Seminal paper on multi-modal background modeling (background that can appear as multiple values, such as fluttering leaves, rippling waves). Popularized the well-known mixture of Gaussians (MoG) technique. Applied MoG to tracking moving objects outdoors across long periods of time to recognize patterns of activity.*

> Stauffer, C. and Grimson, W. E. L., "Learning Patterns of Activity Using Real-Time Tracking," IEEE Transactions on Pattern Analysis and Machine Intelligence, Vol. 22, No. 8, pp. 747-757, August 2000.

* [Robust Salient Motion Detection with Complex Background for Real-time Video Surveillance](doc/embedded_vision/Tian_Motion05.pdf)

    *Another approach to distinguishing interesting salient foreground from uninteresting moving background ("distracting motion" such as multi-modal background: fluttering leaves, rushing water). There are several later archival journal papers that might be useful as well at http://www-ee.ccny.cuny.edu/wwwn/yltian/publications.html*

> Tian, Y., and Hampapur, A., "Robust Salient Motion Detection with Complex Background for Real-time Video Surveillance," IEEE Computer Society Workshop on Motion and Video Computing, Breckenridge, Colorado, January 2005.

##### **Object Tracking**
* [Object Tracking: A Survey](doc/embedded_vision/Yilmaz06.pdf)

> Yilmaz, A., Javed, O., and Shah, M., "Object Tracking: A Survey," ACM Computing Surveys, Vol. 38, No. 4, Article 13, December 2006, pp. 1-45.

##### **Tracking People**
* [Pfinder: Real-Time Tracking of the Human Body](doc/embedded_vision/Wren97.pdf)

> Wren, C., Azarbayejani, A., Darrell, T., and Pentland, A., "Pfinder: Real-Time Tracking of the Human Body," IEEE Transactions on Pattern Analysis and Machine Intelligence, Vol. 19, No. 7, pp. 780-785, July 1997.

* [Detecting Pedestrians Using Patterns of Motion and Appearance](doc/embedded_vision/Viola03.pdf)

> Viola, P., Jones, M., and Snow, D., "Detecting Pedestrians Using Patterns of Motion and Appearance," Proc. of IEEE International Conference on Computer Vision (ICCV 2003), Nice, France, October 2003, available as Mitsubishi Electric Research Lab Technical Report. TR-2003-90 (2003).

##### **Recognizing Action at a Distance**
* [Recognizing Action at a Distance](doc/embedded_vision/Efros03.pdf)

    *"30 pixel man." Good examples of what moving people look like when captured from a distance, e.g., on soccer field. Recognizing activity from very impoverished image blob.*

> Efros, A., Berg, A., Mori, G., and Malik, J., "Recognizing Action at a Distance," Proc. of IEEE International Conference on Computer Vision (ICCV), Nice, France, October 2003.

##### **Datasets**
* Performance Evaluation of Tracking and Surveillance

    *Series of workshops held over the past decade which provide various challenges in video datasets.*

    http://pets2015.net/  
    http://pets2014.net/

* Berkeley Segmentation Dataset and Benchmark

    https://www.eecs.berkeley.edu/Research/Projects/CS/vision/bsds/








