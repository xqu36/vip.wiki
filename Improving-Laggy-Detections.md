# Improve Frame-Queue System for Laggy Detections
### Background
In order to deal with the extra processing time needed when a pedestrian was detected, a frame queue was used. When a detection occurred, the queue size would increase to 15. New frames would be added to the queue, until the queue was full. After this, new frames would only be added as each frame was done being processed. This meant that each frame in the frame queue could be several seconds apart, which results in many missing sections of time.
### Implementation
To improve this system and get better pedestrian detection, a change was made to how the frame queue was implemented. The frame queue size was increased 10 times, to 150 frames. Instead of continuously adding frames to the queue, new frames would only be added after every frame in the queue was processed. This would result in one chunk of time being missing, instead of several sections. This would allow for more consistent frames, and thus better detection. 
### Future Work
This system was not able to be fully tested. However, from the initial testing, it seemed to work as intended. The changes can be found on the [New Frame-queue System branch](https://github.gatech.edu/llerner3/vip/tree/New_Frame-queue_System).

