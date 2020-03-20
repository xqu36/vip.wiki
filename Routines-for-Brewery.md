# Routines for Brewery
- - -
## Purpose
This wiki delineates the strategies implemented to write/run the routines for the brewery.

## Overlay Diagram

The diagram of the brewery:

[[images/PynqIO/breweryoverlay.png]]

The diagram of brewery with labelled valves, heating elements, pumps and tanks:

[[images/PynqIO/diagrambrewery.png]]

The variables used in the python scripts for the routines are shown in the diagram above. All code can be found under the Routines directory on the GitHub [here](https://github.gatech.edu/llerner3/vip/tree/master/brewery/Routines)

## Control Signals
The two-way valves, three-way valves, gas elements, water and wort pumps are controlled by sending control signals to IO pins on either the Arduino Shield or PMOD header.

### Turning on  a relay with IO pins
[[How to: Write Python Scripts for interfacing with PYNQ Z1 PMOD and Arduino IO Pins]] illustrates how to write python scripts that sends control signals to IO pins.

The picture below shows how to connect wires from the PYNQ-Z1 PMODB header to a relay. In this example and external power source is used to power the relay. There is a wire connecting PMODB header's pin at index 0 with IN-1 on the relay. Another wire is connecting ground on the relay with ground on the PMOD header.

[[images/PynqIO/relaytoio.png]] 

[Here](https://drive.google.com/file/d/1ZZUtJkvOBzo7EsHuODzCvbBglfUrxhbH/view?usp=sharing) is a video showing a relay turning on by turning on a switch and passing a control signal through PMOD

### Controlling a valve with a relay signal
Building off of the last section, by sending a control signal to the relay, a valve can be opened and closed depending on if the relay is on or off respectively.

The valve has a red, blue, and yellow wire and the schematics of the valve are shown in the diagram below. Red opens the valve, blue closes, and yellow is ground.

[[images/PynqIO/ABV02_valve_actuator.png]]

The image below shows how to connect a valve to a relay. The red wire connects to normally open, blue to normally closed, and yellow to ground. In this example, 5V from the Arduino shield is used to power the relay.

[[images/PynqIO/valvetorelay.png]]

The overall design of a control signal being sent from the PMODB header to turn on the relay and open the valve is shown below. The relay is connected to the PMODB header using the same method as the previous section; however, the relay is being powered by the 5V on the Arduino shield.

[[images/PynqIO/iopintovalve.png]]

[Here](https://drive.google.com/file/d/106zcrMWnzKzPpwuPKFL3NPG_miIjy1Kk/view?usp=sharing) is a video showing how a valve opening when a switch is turned on and closing when a switch is turned off.

## PWM
The PMOD peripheral also has a PWM generator which is also illustrated in the [[How to: Write Python Scripts for interfacing with PYNQ Z1 PMOD and Arduino IO Pins]] wiki. Below is a video of the PWM used to turn on an led light and change its brightness.

[Here](https://drive.google.com/file/d/1jAx7EVujeQwVeJSue6lSrBdVccZf882Z/view?usp=sharing) is a video showing the PWM PMOD Led implementation

## Next Steps
* Create a PID in software for the heating element that will take in the input of current temperature/set temperature and output the duty cycle needed for the PWM used with the heating element.

* Consolidate control everything routine code with the code used for the temperature sensors and float meter

* Create a simulation program to test the control everything routine


