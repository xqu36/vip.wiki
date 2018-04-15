# Routines for Brewery
- - -
## Purpose
This wiki delineates the strategies implemented to write/run the routines for the brewery.

## Overlay Diagram

The diagram of the brewery:

[[images/PynqIO/breweryoverlay.png]]

The diagram of brewery with labelled valves, heating elements, pumps and tanks:

[[images/PynqIO/diagrambrewery.png]]

The variables used in the python scripts for the routines are shown in the diagram above

## Control Signals
The two-way valves, three-way valves, gas elements, water and wort pumps are controlled by sending control signals to IO pins on either the Arduino Shield or PMOD header.

### Turning on  a relay with IO pins
[[How to: Write Python Scripts for interfacing with PYNQ Z1 PMOD and Arduino IO Pins]] illustrates how to write python scripts that sends control signals to IO pins.

The picture below shows how to connect wires from the PYNQ-Z1 PMODB header to a relay. In this example and external power source is used to power the relay. There is a wire connecting PMODB header's pin at index 0 with IN-1 on the relay. Another wire is connecting ground on the relay with ground on the PMOD header.

[[images/PynqIO/relaytoio.png]] 

### Controlling a valve with a relay signal
Building off of the last section, by sending a control signal to the relay, a valve can be opened and closed depending on if the relay is on or off respectively.

The valve has a red, blue, and yellow wire and the schematics of the valve are shown in the diagram below. Red opens the valve, blue closes, and yellow is ground.

[[images/PynqIO/ABV02_valve_actuator.png]]

The image below shows how to connect a valve to a relay. The red wire connects to normally open, blue to normally closed, and yellow to ground. In this example, 5V from the Arduino shield is used to power the relay.

[[images/PynqIO/valvetorelay.png]]

The overall design of a control signal being sent from the PMODB header to turn on the relay and open the valve is shown below. The relay is connected to the PMODB header using the same method as the previous section; however, the relay is being powered by the 5V on the Arduino shield.

[[images/PynqIO/iopintovalve.png]]



