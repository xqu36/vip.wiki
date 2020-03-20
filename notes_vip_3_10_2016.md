### Meeting Minutes
* Update from embedded vision
  * Megan: created an algorithm to find the centroid of a discovered object
    * works by finding row and column with most in-object pixels
  * Ari: mostly finished road detection
    * a better approach might be to focus only on road detection and infer the crosswalk location based on object tracking showing people walking across the road
  * Mia: working on classifying objects
    * current approach is to use height and width ratio to differentiate between cars and humans
    * works pretty well when a minimum object area is given
* Update from general design - applications
  * Madeleyne: timeline for rest of semester done
  * Jonathan: trying to stream data to server
  * Ricky: designing an averaging filter for the infrared sensor
  * Ryan: dB levels from mic working, next step is to do an FFT at dB peak to determine audio source type
* Update from Security and trust :(
* Update from General Design - Infrastructure
  * Making some progress on FIFO data write port
  * Nick: added GPIO output to baseline design, next step is interfacing with a Linux driver
  * Jake made a box!