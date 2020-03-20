### General Meeting Notes
##### Embedded Vision
* Implementing a voting system for object classification.
    * Car classification
        * Cascade classifier will be used to detect objects in a video stream
    * People classification will be done by building up an accumulated walking path pattern
* Road detection
    * Changing approach to use the path of people to indicate a crosswalk rather than pure image recognition

##### General Design
###### Applications
* Jonathan - working to test script on ZedBoard
* Ricky - Ultrasonic Sensor
    * Implemented a moving average filter
* Ryan - Audio
    * Figuring out how to apply FFTs practically
* Madeleyne - struggling with using the ZedBoard, more to come

###### Infrastructure
* Version 1 feature list available
* Chris
    * Working on strFifo, rootfs, and build script
* Jake
    * Learning how to 3D-print internal parts for the enclosure
    * Also testing GPIO feedback
* Jeremy
    * Still investigating low-level Linux drivers
        * spin-lock is a bit that locks a device
* Nick
    * Tested GPIO output Linux driver
    * Working to make the GPIO devices easily accessible

##### Security & Trust
* my slides, no notes