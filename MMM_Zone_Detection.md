# MMM Zone Detection
An algorithm that will be able to automatically determine the zone of most foreground object activity and censor the other regions of a video feed. The algorithm must be able to adapt continuously to the scene's changing activity and be able to present a relatively static and conservative zone that covered all activity areas. Ultimately, this meant the algortihm had to produce a mask that was a) continuous, b) static, c) conservative, and d) adaptive. These will be used as criteria to evaluate different implementations. This algorithm was created in the Multi-Modal Mean algorithm.

# Implementations
## MMM/Predominance Rate
In the initial implementation of the Multi-Modal Mean algorithm, a predominance map was created using a metric known as the PDRate. The PDRate, in essence, calculated how many times a pixel was not a background pixel, and thus derived it's status as an overall foreground or background pixel. The actual formula is as follows:

`PDRate = ((TotalCount - Result->Count) * 100)/(TotalCount)`

Where TotalCount = Total Freq. Count of all Cells,
      Result->Count = Frequency Count of most Predominant Cell

Using this metric, a Red, Yellow, Green, and Blue map was created to indicate the level of activity in each of the pixels. The first implementation of the Zone Detection algorithm attempted to use this metric to create a zone.

In order to utilize the PDRate, a threshold was determined based on the Red, Yellow, Green, and Blue thresholds of the original implementation and used to determine if a pixel was white or black in the zone detection mask. After a series of tests, where this threshold was altered, it was determined that this, alone could not be used to create a zone that followed all the conditions outlined in the intro. Thus, other variables were found and manipulated to see if a usable zone could be produced.

### MCDTH, CTH, and DecRate
MCDTH, CTH, and DecRate are variables used in the MMM to determine the how cells are created and destroyed for each pixel. The MCDTH is essentially the epsilon for the cell pixel value; it makes up the error bound used to either assimilate a new pixel value into a pre-allocated cell of to create a new cell to express this new value. CTH is the threshold a cell's frequency must be above in order for it to continue to be a cell. At decimation, cells with frequencies below this threshold will be destroyed. DecRate is how many frames the program will process before decimating the cells. Decimation of the cells involves halving the frequency of all cells and destroying cells that do not meet the CTH threshold.

These values were manipulated so that there would be a better zone created using the PDRate, however, despite changes, no zone was able to satisfy the conditions of a good zone in equilibrium.

## Foreground Counter
The foreground counter implementation of the zone detection algorithm required the most changes to the code, both within MMM and within ghr main C++ file used to test. In order to create this implementation, a separate FrmBuf (Frame Buffer) structure was created for the exclusive use of counting the number of foreground objects. Foreground object were kept track in the FrmBuf by incrementing the R, G, and B values of a pixel if it represented a foreground object for the particular frame. This was done using code similar to this:

`(Pixel->R)++;
(Pixel->G)++;
(Pixel->B)++;`

The foreground count was extracted from the Frame Buffer using code similar to this:

`FGCount = ((Pixel->R) + (Pixel->G) + (Pixel->B))/3;`

The incrementing of all the R, G, and B values, as opposed to just one of the values, will prove to be helpful for a different implementation that will be discussed later.

To avoid accumulation of the count, a decimate foreground function was created to reduce the foreground count. Ultimately, a factor of 2/3 was utilized. The code for this looks like this:

`Pixel->R = (Pixel->R)*2/3;`
(repeated for G and B)

This ensured that the foreground count did not exceed 255.

As with the PDRate implementation, a mask had to be created, and thus a threshold had to be determined. After multiple tests, it was determined that the optimum threshold was 15.

This implementation was able to produce a "paintbrush" effect where foreground objects would leave a track of white as they moved across the field of view. Since this implementation counted foreground objects and any value above the threshold would show up as white on the mask, it was necessary to open the mask to reduce the amount of white-pixel noise on the perimeter of the intended zone. After opening, this implementation produced very continuous, static, and conservative zones, but its adaptability had yet to be determined.

## Otsu's Method
