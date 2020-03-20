### Meeting Notes
* Embedded Vision
  * video demo showed functional object tracking
  * update from Megan
    * still working on finding the centroid of objects
      * comparing masked pixel and rectangle approaches
    * testing out differentiating between objects using color
      * having some difficulty 
  * update from Ari
    * watershed algorithm works well for road detection, but requires too much tuning
* Security and Trust - killin' it per usual
* General Design
  * Applications
    * sensor data is being collected as CSV in parallel threads
      * data moved to one JSON after this point
    * testing unified master script ASAP
  * Infrastructure
    * Jeremy fixed a bug in the FIFO
      * TX/RX implemented
    * Chris
      * ready to test AXI_FIFO LKM
      * documentation, SD card prep, etc.
    * Jake
      * working in Vivado
      * creating a CAD model of the box