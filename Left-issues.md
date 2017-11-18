* ### This semester mongoDB and sensor does not work. So we do not get a chance to test our
      in-memory sql table for real time update.

* ### We changed threadedpoll.py and SSLClient.py in fpga -> sw -> apps -> ev. we gave a interval
      for temperature, pressure, and COaverage, but cannot test it. (if it can work, it will help
      filter database)

* ### We collaborate with security and trust group. They want to add one more column about flag.
      This flag has 7 bits which stand for 7 sensors. It can test which sensor send data is empty.
      If it empty, it will send 0. If not, it will send 1. We add extra column in modified_3.csv 
      file and data type is string. If this idea work, it will help our database build a lot. But
      we still cannot test it now.