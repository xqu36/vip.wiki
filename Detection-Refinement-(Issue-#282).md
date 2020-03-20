**Shadow detection in cases of rapid illumination change within a scene**

Rapid illumination change within scenes has proven to be a huge problem that affects the creation of background models. Algorithms are often tricked into thinking that parts of the foreground account for the background due to the sharp and sudden changes in pixel intensity.  This makes it harder the shadow detection and removal processes and also for pedestrian tracking to be accurate if at all possible.

I spent approximately 3 weeks of research looking into various kinds of compensation algorithms. I considered the Edge Detection and Image Segmentation System (EDISON) and also the Efficient Graph Based Image Segmentation (EGBIS). I decided that the BigBackground algorithm will be most suitable for our cause. Compared to other algorithms, Big Background algorithm was found to be the most effective algorithm because in terms of classification accuracy, tracking accuracy, runtime and quality of object appearance. In terms of speed of execution, it ran at almost the same rate as the simplest compensation techniques. The dominant chromatically self-similar regions of the scene usually account for about 50% of the scene. 


![](https://github.gatech.edu/raw/llerner3/vip/VIP_Fall2017/fpga/sw/apps/ev/samples/Screen%20Shot%202017-11-30%20at%2013.18.13.png?token=AABGMxUZEw_TUml1QinNee9le2luG02Qks5aKt5TwA%3D%3D)

This was the plan I laid out for the correct usage and implementation of the BigBackground algorithm. Firstly, teh three main parameters of physical shadow detection had to be assessed for sensitivity. The three main parameters of had to be assessed for sensitivity. These parameters have to be incorporated into an adaptive model as a way of correlating the environmental properties of an algorithm's parameter and also automatically calibrating the algorithm for optimized shadow removal. This can be done in five steps as suggested by Jay Danner in his thesis "Adaptive Shadow Removal for Variable Environmental Conditions" (Georgia Tech, May 2017) 

![](https://github.gatech.edu/raw/llerner3/vip/VIP_Fall2017/fpga/sw/apps/ev/samples/Screen%20Shot%202017-10-19%20at%2005.47.05.png?token=AABGM1eYYAqYetrZNbYSgpqkYxB00N5Rks5aLjHYwA%3D%3D)

**1.** **Determine optimal value of parameter (per frame):** In accordance with our sensitivity
analysis, each frame of a dataset has an optimal value for the selected parameter, i.e., there is                 an optimal value for which shadow removal is maximized. 

**2. Quantify environmental properties:** Observed environmental properties are the most
influential factor for creating an adaptive model. 

**3. Correlate optimal parameter value and environmental properties:** For each dataset, optimal
parameter values and environmental properties are recorded for each frame. By
analyzing the correlation between the two sets, we receive a quantitative understanding
of how well that environmental parameter would serve as the basis for an adaptive
model. For example, if our optimal parameter value increases by x% from frame 1
to frame 2, and our environmental property also increases by x% from frame 1 to
frame 2, that environmental property may be used to predict an appropriate value of
our algorithm parameter. Consistent correlations are sought across each dataset to
eliminate false positives.

**4. Improve/evaluate correlations:** Many environmental properties exist that may not
display direct correlation with a parameter’s optimal value. We instead utilize these
indirect properties as modulators to improve correlation observed with a primary environmental
property. Multiple contributing environmental properties are combined
to improve correlation and thereby shadow removal. 

**5. Create general model for selected parameter:** Incorporating direct and indirect correlative
environmental properties, we construct an adaptive model capable of calculating
a new value for the algorithm parameter that improves shadow removal. This
model is independent of dataset, and is calculated per frame, rather than applied to
every frame in a dataset. 

![](https://github.gatech.edu/raw/llerner3/vip/VIP_Fall2017/fpga/sw/apps/ev/samples/Screen%20Shot%202017-11-30%20at%2010.54.21.png?token=AABGM7n_VO3sPDqHEf01_1GsBHTygS5Vks5aLjdswA%3D%3D)

Left: Multimodal mean predominant image from Ford1 dataset. Center: Color palettes Right: Big Background maps 
Parameter assignments: Cnum = 15, Rth =20 and Rsize =16

**Big Background Modelling Technique and Parameters**

Two main data structures implemented:
 
1.)	**Co** – This is the reduced color palette. It consists of a list of RGB colors, which all represent a region in the BigBackground. The palette is made of the most frequently occurring colors that satisfy a spatial density constraint.

2.)	**Map** – This represents an entry for each pixel. It consists of elements which are indices into the reduced color palette list.  When a pixel in an image matches one of the reduced color palette colors, the pixel’s entry in the map points to the corresponding color palette entry, and the pixel is declared to be in the BigBackground region! This is the process of branding. 

  

**Generation of BB Region** :- The image is separated into square tiles (Rsize by Rsize) If a tile color matches a global color within a specific threshold, then that pixel is averaged with that color; otherwise it is appended to the end of the list. After an entire tile has been evaluated in this way, colors that occur frequently enough are added to a global color list.  Once this is finished the global color list is sorted in descending order by frequency of occurrence. The colors in the list are subsequently converted from a ratiometric representation to a scalar representation (running sum for each color channel is divided by the number of times it was observed). The image is scanned again to determine how many pixels math each scalar color list entry because average colors may have drifted since early tiles were examined. The list is sorted again in order of descending pixels. The BigBackground model is constructed by comparing each pixel from the background model with each entry in the palette.

**Maximum Component Difference** , (MCD) is implemented in the BigBackground code for the pixel comparison routines. MCD = MAX(abs(R1-R2), abs(G1-G2), abs(B1-B2)). MCD technique is preferred to other techniques such as the SAD (Sum of absolute differences)


Left: Multimodal mean predominant image from Ford1 dataset. Center: Color palettes Right: Big Background maps 
Parameter assignments: Cnum = 15, Rth =20 and Rsize =16



**Parameters used in generating the BB model**

1.)	Cnum – Number of colors allowed in the color palette 

2.)	Rsize – Size of tiles used to create the regional color lists 

3.)	Rth – Pixel density required for a color to be preserved in 

**Metrics used to gauge the efficacy of the BigBackground algorithm**

1.)	BB Coverage – percentage of frame’s pixels classified as BigBackground

2.)	BB Stability – percentage of BB’s pixels that continue to match their predominant pixel values


![](https://github.gatech.edu/raw/llerner3/vip/VIP_Fall2017/fpga/sw/apps/ev/samples/Screen%20Shot%202017-11-30%20at%2016.54.08.png?token=AABGM2-YMRddGzyMZUdarxiZdss6O3Keks5aLjf0wA%3D%3D)

Effect of CNum on BB Coverage. We can see that coverage is gradually increasing approximately linerally with parameter CNum



**Illumination compensation Approach** 

The scene radiance is proportional to the product of the reflectance R of the scene surface and the irradiance E striking the scene. 

				F(x,y) = E(x,y).R(x,y) 

The functions depend on the specific (x,y) point being considered in the scene and on the relative angles between light source, surface and observer. The general change in the appearance of a scene F due to a change in illumination is described as functions of changes in intensity (I), spectrum (w) or the incident and the observed azimuth (θi,θo) and elevation (φo,φi) with respect to the scene. 

                             ΔF(x,y,θo,φo) = ΔE(I,ω,θi,φi). R(x,y)    

Due to the fact that we are only concerned with the internal illumination changes, we can assume that light sources are also stationary. Either that or it is moving sufficiently slowly enough to be approximated as stationary. This necessitates the removal of the dependence of the scene changes on changes in the relative positions of the source and observer. Therefore changes in S (observed scene) are due to the changes in illumination intensity and spectrum applied to the reflectance of the scene.

                            ΔF(x,y) = ΔE(I,ω). R(x,y) 

The compensation methods that rely on local pixel statistics usually base a pixel's compensation based on the average change of nearby pixels within a window. This specific approach will approximate all surfaces as responding equally to illumination changes as mathematically represented in (1) or (2) if the model has separate parameters for each color channel to accommodate spectrum changes.

                           ΔF(x,y) = ΔE(I)       (1)
                           ΔF(x,y) = ΔE(I,w)     (2)









**Key Observations**

The parameters Rsize and Rth are observed to have very small and unpredictable effects on the BigBackground coverage and stability. These parameters  usually don not change the coverage and stability of the BigBackground by more than two percent. However, the parameter chages depend almost entirely on the scene. Rsize increases coverage in some sequences, while decreasing coverage in others. This allows Rsize and Rth to be chosen to maximize computing performance.
For instance, increasing Rsize from 5 to 19 reduces the overhead of processing each tile, and increasing Rth from 10 to 32 places more stringent requirements color density within each tile, thereby reducing the number of colors to be sorted and searched through in the global list. The main tradeoff to consider when tuning BB parameters is BB coverage versus BB stability. Additional pixels identified as BB tend to be less stable than those pixels previously identified. Color palette sizes (Cnum) of 15 to 20 are generally observed to capture the most significant background structures without capturing unnecessarily small features.

**Future Work**

Future work should involve performing shadow detection techniques on the optimized BigBackground models. This aligns with the initial goal of my research—to improve shadow detection and subsequent removal under rapid illumination change cases. Performing of shadow removal on the outputs of BigBackground  However, exploration of other compensation techniques should not be ruled out as other techniques may prove to be more useful in some cases.
Other than that, future work should focus on illumination compensation in terms of object tracking. Object tracking is the most important aspect of the many computer vision processes that our Embedded Vision team is focused on. Research activity in this area would focus more on separating foreground (changing regions of interest) from background (stationary regions of uninteresting motion). The background models are usually subtracted from the image while foreground pixels are aggregated together to form "blobs" or objects. 

**Main source**: A Dissertation by Michael Ryan Bales. “Illumination Compensation in Video Surveillance Analysis.” Georgia Institute of Technology, May 2011.

