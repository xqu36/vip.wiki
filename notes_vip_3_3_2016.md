## Meeting Notes

* Updates
    * Embedded vision
        * Jay implemented object tracking for cars and people
        * Ari is using kmeans and Otsu's method for object classification
        * Megan is exploring other algorithms (watershed?) for object classification
        * Mia is working to port code developed for OpenCV 3.0 to OpenCV 2.4.8
    * General Design
        * Applications
            * Ryan is using FFTs of audio samples to build up audio profiles for different objects
            * Ricky plotted ultrasonic data to investigate accuracy
            * Madeleyne was able to detect individual people with an ultrasonic sensor
        * Infrastructure
            * Timeline for semester - software finalized by end of March, construction and testing by end of April
            * Demo Linux kernel device drivers have been completed
            * LED dimmer from Linux OS in progress (demo of hardware controlled from OS)
            * AXI Driver - Jeremy implemented read and write registers for use in INIT, TRANSMIT, and RECEIVE commands
    * Security and Trust
        * Multiboot is a slow and steady crawl...progress is being made
        * AES encapsulation with RSA works well! moving data transfer to rsync