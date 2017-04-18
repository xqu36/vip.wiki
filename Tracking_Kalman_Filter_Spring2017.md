##Tracking: Kalman Filter (Issue #167)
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

![foru](https://github.gatech.edu/storage/user/3272/files/c3eb3820-b76c-11e6-8d00-7a6f4d7870af)

* The tracker with the lowest calculated weight will be assigned to the measure point.

This approach will correctly assign the tracker to the detected point when paths cross
![inter](https://github.gatech.edu/storage/user/3272/files/9241e206-b771-11e6-8f71-f46374233e14)

In this example both trackers will be correctly assigned to the corresponding detected points


### Tracking: Kalman Filter Simulation
***
The structure of the tracking feature of the simulation can be directly translated into tracking in our application.

Multi-target tracking requires a Kalman filter per target as well as a way to correctly assign the tracker to it's corresponding target. The tracker and target(measured point) are presented as objects along with attributes that will aid us in providing the correct assignment.

Tracker:
* Kalman Filter
* Average Angle
* Predicted Point
* Assignment Boolean Value

Detected/Measure Point:
* Point
* Assignment Boolean Value
* Size*
* Color*
* Other attributes*

"*" denotes attributes that are not included in the simulation code.

Because we are tracking multiple targets, all the trackers and targets will be kept in their corresponding arrays.

**Assignment Algorithm(In a Nutshell)**:

* For each target/detected point, traverse through all trackers to find an unassigned tracker that provides the minimum weight and assign that tracker to the target.
* If the target has not been assigned after traversing through all the trackers, then create new tracker.
* If the number of trackers is greater than number of targets, remove all unassigned trackers.

### Problems
- Current approach for assignment does not ensure fairness for assignment. The order in which the weights are being calculated can effect the result assignment.
- Ensuring fairness to the current assignment algorithm requires is O(n^3).

