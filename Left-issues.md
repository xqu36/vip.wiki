* Unfortunately this semester, the MongoDB was not receiving any data since none of the nodes out in the field were working. Therefore, we were not able to test any of our work. 
    * [Issue #276: Front end Development](https://github.gatech.edu/llerner3/vip/issues/276)
    * [Issue #277: Real-time updates & User selection](https://github.gatech.edu/llerner3/vip/issues/277)

* Files such as: thrededpoll.py, SSLClient.py were modified.
    * The files are located in: fpga -> sw -> apps -> ev.

* Code was added for **Temperature**, **Pressure**, and **COaverage**, but were unable to test it.

* ### We collaborate with security and trust group. They want to add one more column about flag.
      This flag has 7 bits which stand for 7 sensors. It can test which sensor send data is empty.
      If it empty, it will send 0. If not, it will send 1. We add extra column in modified_3.csv 
      file and data type is string. If this idea work, it will help our database build a lot. But
      we still cannot test it now.