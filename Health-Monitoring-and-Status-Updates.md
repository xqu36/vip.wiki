# Health Monitoring and Status Updates
When deploying any kind of embedded system, it will be necessary to monitor and report on different parts of the system to indicate the health or status of the system. This monitoring may only need to be done internally, reporting only as a feedback loop inside the system. But sometimes, as is the case with the Tech-cities nodes, it is necessary to monitor the system from a central location.

These nodes are currently deployed on a street spanning several city blocks with plans to deploy across a whole city. They can only be reached by a bucket truck, which makes accessing them very costly. In such a situation, it will be advantageous to have data to determine what was happening before, during, or after an event of interest and to determine if a node should be serviced. A health monitor could reduce the monetary and time cost associated with operating a network of nodes.

## Events of Interest
* power issues
   * total power loss/unexpected reboot
   * brownout
* sensor issues
   * loss of power to sensor
   * sensor doesn't respond to command
   * sensor collects unexpected/questionable/unsecured data
* efficiency issues
   * sensors data collection rate below certain threshold
   * power consumption above/below certain threshold
   * network communication slow/laggy/lost
   * data from node is corrupt/incomplete
* security issues
   * phycial attack
   * data received from a node not on whitelist
   * sent data is being accessed from network
   * video capture is no longer anonymous

## States
Each of these events of intrest will signify that the node should be in one of three operating modes: Normal Operation, Fail Operational, and Fail Safe.
### Normal Operation
Normal Operation will occur when the node is operating under normal conditions. The data collected during this time will not be flagged. The 
### Fail Operational
### Fail Safe

## Pseudo Code