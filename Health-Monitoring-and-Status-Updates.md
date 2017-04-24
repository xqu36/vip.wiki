# Health Monitoring and Status Updates
When deploying any kind of embedded system, it will be necessary to monitor and report on different parts of the system to indicate the health or status of the system. This monitoring may only need to be done internally, reporting only as a feedback loop inside the system. But sometimes, as is the case with the Tech-cities nodes, it is necessary to monitor the system from a central location.

These nodes are currently deployed on a street spanning several city blocks with plans to deploy across a whole city. They can only be reached by a bucket truck, which makes accessing them very costly. In such a situation, it will be advantageous to have data to determine what was happening before, during, or after an event of interest and to determine if a node should be serviced. A health monitor could reduce the monetary and time cost associated with operating a network of nodes.

## Events of Interest
All events are from the node's point of view (NPOV) unless specified that they are from the server's point of view (SPOV).
* power issues
   * total power loss/unexpected reboot
   * brownout
* sensor issues
   * loss of power to sensor
   * sensor doesn't respond to command
   * sensor collects unexpected/questionable/unsecured data (SPOV)
* efficiency issues
   * sensors data collection rate below certain threshold
   * power consumption above/below certain threshold
   * network communication slow/laggy/lost
   * data from node is corrupt/incomplete (SPOV)
* security issues
   * phycial attack
   * data received from a node not on whitelist (SPOV)
   * sent data is being accessed from network (SPOV)
   * video capture is no longer anonymous

## States
Each of these events of interest will signify that the node should be in one of three operating modes: Normal Operation, Fail Operational, and Fail Safe.
### Nominal Operation
Nominal Operation will occur when the node is operating under normal conditions. The data collected during this time will not be flagged. The external health monitor display will indicate normal operation.
### Fail Operational
Fail operational will occur when the node operating under less than optimal conditions. The data collected during this time will be flagged and buffered if needed. The health monitor display will indicate less than optimal conditions. Events that would send node into fail op state would be:
* sensors data collection rate below certain threshold
* power consumption above/below certain threshold
* network communication slow/laggy/lost
* data from node is corrupt/incomplete (SPOV)
* loss of power to sensor
* sensor doesn't respond to command
* total power loss/unexpected reboot

Once the node enters the fail op state, it will remain until nominal conditions are met again. This might last for a single clock cycle or may continue for an indeterminate amount of time. Specific events of interest (i.e. unexpected reboot/power cycle, corrupt data transmission), when occurring for a specified amount of time or a specific number of times, may send the node into fail safe state. 
### Fail Safe
Fail safe will occur when the node has encountered an event of interest that is detrimental to the operation of the node. All data transmission will stop. The health monitor display will indicate that the node is in Fail Safe state and should be investigated. Events that would send node into fail op mode would be:
* phycial/cyber attack
* data received from a node not on whitelist (S-POV)
* sent data is being accessed from network (S-POV
* video capture is no longer anonymous

Once the node enters fail safe state, it will remain in that state until the node is serviced. The fail safe state causes the node to stop receiving data from the sensors, and to wipe any sensitive information (white-list, SSH keys, etc.) from the node. The node will then remain in a low power state while sending a distress signal to the server indicating fail safe state.
## Arty Health Monitor and Power Control
The ARTIX-7 35T FPGA (Arty) development board is used to send and receive a response signal to the Zed board to check if the Zed board is functional. Once every hour, the Arty will send a signal (0 or 1) to the Zed and wait 1 minute for it to respond. If the Zed is functional, it will send back the same signal. If the Zed is hung up in a process or has crashed (i.e. doesn't send back the signal), the Arty will turn off the power relay, cutting power to the Zed. After 5 seconds, the Arty will re-power the Zed. Also, once a day, the Arty will completely reboot the system, allowing the Zed to reset for the next 24 hour period.

### VHDL Implementation of State Machine
The Arty uses a VHDL implementation of a simple Moore state machine to determine when it should send either a '1' or a '0' to the ZED board, to control the relay that supplies power to the ZED, and to determine what the Arty should do based on what signal the ZED sends back. The following table shows the state transitions for the state machine. Each Moore output is solely dependent on the current state of the machine and each 'X' in the inputs indicate a 'do not care' input.

![ARTY Transition Table](https://drive.google.com/open?id=0B_vb3w0HCTrpa0pidlBsaEJuQmM)