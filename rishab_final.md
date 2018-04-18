# Region of Interest Determination
## Objective
The main objective of this semester was develop a simple method of identifying the train tracks and determining a region of interest to narrow down the scope of any additional train detection and characterization algorithms. This is building on previous work by Rishab Mokkapati on the train detection algorithm, linked below:

[Rishab's Train Detection](https://github.gatech.edu/llerner3/vip/wiki/Train-Track-Detection)

This semester focused on identifying the four points needed to run warpPerspective, the first, and most important step in the process developed in the above wiki page. This was important step since it would dictate what the region any additional analytical or characterization algorithms would use to conduct their tasks. As a result, this took the whole semester, since a proper algorithm had to be decided to ensure that the region was not too large which would defeat the purpose of narrowing down the selected region, or too narrow, which would provide no useful data.

Below, I will discuss the different approaches I came up with, with the guidance of Andrew and Dr. Wills, I discuss the advantages and disadvantages of each. To conclude, I will provide my choice, with some design considerations I made, as well as a few demo images.

## Approaches
I worked on 4 main approaches for this semester: Convex Hull, Grouped Line, Inter-Line Slopes, and Longest Line. Each had some advantages, which is what drew me to they idea, but eventually, the disadvantages of the first three made me move on to another idea. Below, I will detail the ideas behind it, and discuss the pros and cons of the ideas.

### Convex Hull
This was an idea that I had approached 