### Meeting Notes
* General Design
    * Applications
        * Sensor data packaging
            * JSON format includes timestamp, validity, datatype, data values, and more if necessary
        * Ultrasonic Sensor
            * Logged data via Arduino, now moving to Raspberry Pi 2
        * Audio
            * Learning about FFTs and how to find the frequency profile of a car, person, etc.
    * Infrastructure
        * Case chosen
        * Still figuring out how to work with QSPI
        * rootfs on repo
* Embedded Vision
    * Thresholding is giving good results for contours
    * This in turn has been improving the ability to find the centroid of objects
    * Find the centroid reliably is crucial for reliable object classification
* Security and Trust
    * Jude and Michael are working on FSBL
    * Thomas is working on data transmission and will eventually transition to in-situ system attestation
* Other items of note
    * For design purposes, we can limit our constraints to those imposed by the crosswalk in front of the CRC