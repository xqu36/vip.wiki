# Objective
The main objective of this semester was develop a simple method of identifying the train tracks and determining a region of interest to narrow down the scope of any additional train detection and characterization algorithms. This is building on previous work by Rishab Mokkapati on the train detection algorithm, linked below:

[Rishab's Train Track Detection](https://github.gatech.edu/llerner3/vip/wiki/Train-Track-Detection)

This semester focused on identifying the four points needed to run warpPerspective, the first, and most important step in the process developed in the above wiki page. This was important step since it would dictate what the region any additional analytical or characterization algorithms would use to conduct their tasks. As a result, this took the whole semester, since a proper algorithm had to be decided to ensure that the region was not too large which would defeat the purpose of narrowing down the selected region, or too narrow, which would provide no useful data.

Below, I will discuss the different approaches I came up with, with the guidance of Andrew and Dr. Wills, I discuss the advantages and disadvantages of each. To conclude, I will provide my choice, with some design considerations I made, as well as a few demo images.

# Approaches
I worked on 4 main approaches for this semester: Convex Hull, Grouped Line, Inter-Line Slopes, and Longest Line. Each had some advantages, which is what drew me to they idea, but eventually, the disadvantages of the first three made me move on to another idea. Below, I will detail the ideas behind it, and discuss the pros and cons of the ideas.

## Convex Hull
This was an idea that I had approached early on in my work on train track detection. The essence of this idea is simple: imagine a wooden board with nails randomly nailed into the board. Then take a rubber band and wrap it over the whole group of nails. The band will only touch the outermost nails. Convex hull works in a similar way.

### Advantages
* Implementation relatively straightforward, considering analogy given above
* Could reduce need for extensive testing of adaptive Hough Lines implementation since it could ignore most extraneous lines

### Disadvantages
* Convex Hull does not work in the way the analogy was presented
* Uses contours to identify the contours of an image, rather than points
* Complicated implementation in general

### Verdict
The Convex Hull implementation was too complicated to continue working on, and it may be too expensive for an embedded system, so I moved on to another implementation

## Grouped Lines
The idea of this implementation was to come up with a set of grouped lines, and then identify which set of grouped lines contained the most number of lines

### Advantages
* Based on other methods of identifying lines and circles that use voting-based algorithms

### Disadvantages
* Very complicated
* Would probably require considerable memory to store the grouped lines and keep track of votes to them
* Disproportionate weight on the first line sampled, which could affect the efficacy of the algorithm

### Verdict
This was a very good idea, but the biggest issue was making sure that the first line checked did not have more power over the final group line than the last one checked (i.e. giving each line equal voting power). As a result, we moved on to another method to act as a check for grouped lines.