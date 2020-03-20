* Unfortunately this semester, the MongoDB was not receiving any data since none of the nodes out in the field were working. Therefore, we were not able to test any of our work. 
    * [Issue #276: Front end Development](https://github.gatech.edu/llerner3/vip/issues/276)
    * [Issue #277: Real-time updates & User selection](https://github.gatech.edu/llerner3/vip/issues/277)
    * [Issue #279: Data transfer improvement](https://github.gatech.edu/llerner3/vip/issues/279)
    * [Issue #290: MySQL Database Update](https://github.gatech.edu/llerner3/vip/issues/290)
        * This issue is to install SQL Server on the Techcities server. Meaning, the OS on the server has to be upgraded to Ubuntu 16.04 or above.

* Files such as: thrededpoll.py, SSLClient.py were modified.
    * The files are located in: fpga -> sw -> apps -> ev.

* Code was added for **Temperature**, **Pressure**, and **COaverage**, but were unable to test it.

* Security and Trust group requested to add a new column to the table for error detection. A flag column. 
    * The flag has 7 bits - 7 sensors.
    * Empty sensor data will raise this flag. (0 for empty, 1 for not empty)
    * modified_3.csv file has been edited for this issue.
    * Recently closed issue: [Issue #301: Adding Good/Bad Flag to DB for Data Points](https://github.gatech.edu/llerner3/vip/issues/301)