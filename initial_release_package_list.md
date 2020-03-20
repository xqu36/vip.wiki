Packages listed here have been tested for their intended use. All entries in the list should have the package name, version used, and a brief description explaining why the package is necessary and what it accomplishes.
#### gpsd
###### What
GPS daemon to receive NMEA protocol 0183 data from GPS devices and make it locally available via a socket server
###### How to Use
Start (as root) with ```gpsd -F /var/run/gpsd.sock /dev/ttyPS1```
###### Why
Necessary to report near real-time location of each sensor node

#### python-GPS
###### What
Python module for interacting with a gpsd socket. Useful for gathering data into JSON format.
###### How to Use
The following is a basic example script that would output the current time once it is received from a satellite fix. An instance of gpsd must be started prior to using the module.
```
#!/bin/python

import gps

# Listen on port 2947 (gpsd) of localhost
session = gps.gps("localhost", "2947")
session.stream(gps.WATCH_ENABLE|gps.WATCH_NEWSTYLE)

while True:
    try:
        report = session.next()
        print report
        # Wait for a 'TPV' report before displaying the current time
        #if report['class'] == 'TPV':
        #    if hasattr(report,'time'):
        #        print report.time
    except KeyError:
        pass
    except KeyboardInterrupt:
        quit()
    except StopIteration:
        session = None
        print "GPSD has terminated"
```
###### Why
A good portion of our data-gathering is done in Python, so it makes sense to continue on that path.

#### wpa_supplicant
###### What
Daemon to interface with a wireless device. In our case, this is an Edimax 7811Un USB WiFi dongle.
###### How to Use
Take a look at the relevant issue ([#123](https://github.gatech.edu/llerner3/vip/issues/123)) on llerner3/vip
###### Why
Essential for internet access on boards

#### libopencv-dev
###### What
Pre-built ARM packages for OpenCV 2.4.8.
###### How to Use
...code with the OpenCV API.
###### Why
EV's lifeblood.