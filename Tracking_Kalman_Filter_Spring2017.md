## Tracking: Kalman Filter (Issue #167)
### Kalman Filter
***
This is an algorithm that uses a series of measurements observed over time containing  statistical noise to predict future steps.
Common applications of the algorithm include guidance, navigation, and control of vehicles, typically aircraft, as well as trajectory optimization.
The algorithm works in a 2-step process:
* 1. Kalman filter provides a predicted estimate of the next step based on its prior knowledge of the state.
* 2. Once the outcome of the next step is observed, the estimates are updated with the observed outcome.

The 2-step process of the algorithm can be shown in the flow chart below:
![kalman](https://github.gatech.edu/storage/user/3272/files/a294c098-b76b-11e6-830f-0452d1bce237)

Kalman filter provides the solution in solving the problem of tracking a single target. When implementing this algorithm for muli-target tracking, we are using nearest neighbor to assign the existing trackers to the new detection list so that we can accurately count the number of pedestrian in the frame over some duration rather than just counting the number of detection in each frame which is not an accurate means of counting the pedestrians. We can easily add more parameters to the assignment process such as major color output of each detection or the velocity of the detection(since the velocity is usually constant over a couple of frames).

### Tracking and Assignment Scheme
***

* Use Kalman filter as our "tracker" to track the measured target and predict the next step/next location of when the target may be in the following frame.
* Use the shortest distance calculated from previous measurement and accurately assign the trackers to the detected pedestrians.

* The tracker with the lowest calculated weight will be assigned to the measure point.

![Kalman](https://github.gatech.edu/llerner3/vip/wiki/images/EV/Assignment.png)

This approach will correctly assign each tracker to the detected points and return the number of trackers erased as an increment in pedestrian count.

In this example all the trackers will be correctly assigned to the corresponding detected points and if one tracker is not assigned in a frame or if the number of trackers are greater than the number of detected points then that tracker is removed and the pedestrian count increases by one, indicating that one pedestrian walked out of the frame.

### Extra pedestrian count due to fluctuating detection.

* One major problem with this assignment method is that detected points are not highly reliable and sometimes pedestrians keep switching from being detected to not detected every couple of frames. So this causes our algorithm to erase and create more trackers and hence adding to the pedestrian count when it should not. One solution to this problem was to keep the tracker alive for longer and make it follow the same path so that if in future the detected points come up again then it will be assigned again and no false pedestrian will be counted. 


**Assignment Algorithm(In a Nutshell)**:

* For each target/detected point, traverse through all trackers to find an unassigned tracker that provides the minimum weight and assign that tracker to the target.
* If the detected point has not been assigned after traversing through all the trackers, then create new tracker.
* If the number of trackers is greater than number of targets or if a tracker is not assigned to a detected point then keep it alive for some frames(15 currently) and make it follow the old path that the detection it was assigned to was following and if after certain frames it still remains unassigned then remove that tracker and pedestrian count is incremented.

### Problems
- Current approach for assignment is not 100% accurate but more parameters can be added to make it even more robust.
- In the case when a tracker is not assigned to any detection, keeping it alive and using the Kalman Filter on the tracker to keep it following its older path by calling the prediction on the tracker itself didn't work. One workaround to this problem was calculating the delta x and y values for the detection the tracker was assigned to and then using that to increment the tracker's position. Thus making it follow almost the same path that the detection is following since the detection's velocity does not change significantly over a few frames.

