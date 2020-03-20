# Introduction

This will introduce the user to the design of the currently developed printed circuit board (PCB). PCB's are great for combining individual circuit components onto a clean and simple board. KiCad, a simple but powerful open-source tool, was the software used to create the schematics and PCB footprints. It works across Windows, Mac, and Linux environments, and can be downloaded for free [here] (kicad-pcb.org).  

# Using KiCad
## The Design Flow

For those new to PCB design, please refer to this [Getting Started Guide] (http://kicad-pcb.org/help/getting-started/) from KiCad for a quick how-to tutorial of the process. For future edits of the board, a flow similar to the one listed below should be followed: 

1. Open eeschema to edit schematic
1. Create any symbols and footprints not in library
1. Make necessary changes to the schematic 
1. Assign footprints to schematic components
1. Run ERC, generate netlist, and save schematic
1. Open pcbnew to edit board
1. Import netlist to update board with new/deleted components 
1. Reorganize footprints and traces of components
1. Verify and test board with DRC
1. Save board and generate production files


Any new embedded devices not in the component library of KiCad will probably require the creation of a new schematic symbol and pcb footprint before it can be integrated. The rest of this article will guide the user in doing just that. 

For more detailed information on using Eeschama, visit this [website] (http://docs.kicad-pcb.org/stable/en/eeschema.html).


## Updating the Schematic and PCB Layout
### Creating New Schematic Symbols

Before creating a new symbol for a device, gather the following:

- number of pin connections
- name/purpose of each pin (i.e. Vcc, SDA, Gnd, etc.)

Follow these steps to creating a new symbol: 

1. Open the Schematic Library Editor.
2. Place a new pin. Number and name it according to the actual device. The pins can be placed anywhere (this makes connecting components in the schematic much cleaner-looking), but just make sure that each pin is numbered correctly. 


3. Select the "add graphic rectangle to component body" icon and trace around the pins. 
4. Name the component's symbol. 
5. Save the symbol. A library called "v1.1-cache.lib" was created to house any of the components needed for the 1.1 version of the PCB. Therefore, save the newly created symbol under that library or a new similar library for future versions of the project.


## Creating New Device Footprints

After making the schematic symbol, the next step is to create the footprint for the new device. Before drawing the footprint however, gather the following information:

- length and width of device
- width of each pin
- length between each pin
- length between pins and edge of device 

*Note: dimensions can be in either mm or inches. Take note of which is used and stick to it throughout the rest of the process. If inches is chosen, know that pcb design applications use "mils" as the dimensional unit, which is a thousandth of an inch (1 mil = 0.001 inches).

Now, on to drawing the footprint!

1. Begin by opening the PCB Footprint Editor. 
2. Select a working library; to keep everything for the project together, select the current v1.1 library or create a new one to house new components for future versions. 
3. Select the "New footprint" icon in the toolbar. 
4. Select the grid size (upper left corner). Common is to use 2.54 mm (100 mils) which is the equivalent to 0.1" -- the standard length between each pin on an embedded device. 
5. Place a new pad and press E to edit it. 
6. Number the pads similar to how the device has its pins organized and select the correct pad type (SMD or Through-Hole). Under the "Drill" section, type in the size of the pin (usually 1 mm). Press OK. 
7. Place remaining pins exactly to the measurements taking beforehand. 
8. Select the "add graphic line or polygon" and draw the device according to its dimensions. Double-click to finish drawing. 
9. Save the footprint to the current active library. 

### Adding the New Symbol to the Schematic

Open Eeshema and load the current version's schematic diagram. Click on "Place component" and then click anywhere on the schematic. Look for the new symbol under the library it was saved under to place it on the schematic. If the new device will need to connect with other external devices (those outside the PCB), then simply add a connector pin (found under the "conn" group) and connect the wires to it from the device. Run the Electrical Rules Check (ERC) to verify there are no lose connections; re-wire if necessary. Next edit the device's info by hovering over it and pressing 'E.' Click on "Footprint" and then the "Assign Footprint" button. Select the footprint that was created for the device. Generate the Netlist file and save it under the project folder with the other files (follow a similar naming convention for the current version that is being worked on). Save the schematic and exit.

### Adding the New Footprint to the PCB Editor

Open Pcbnew and load the current versions PCB layout. Select the "Read netlist" icon; if there were any footprints that were updated as well, select "Change" under the "Exchange Footprint" section. The new footprint and new ratsnest connections will appear. Move the footprint to the desired location and connect the devices using the tracks. Remember: tracks should not have sharp 90 degree turns; instead draw tracks with max of 45 degree turns. The top layer is usually for power and signal routers, while the bottom is reserved fro ground connections.  However, if it seems impossible to connect the power/signal tracks without intersecting, then try using vias to complete the connection by switching layers to avoid intersections. Run the Design Rules Check (DRC) and correct any errors. Save the board.

### Adding Components Already Found In KiCad Library

A similar process to that listed above is followed for updating the PCB with new circuit devices. For example, if a new resistor is to be added, first add it to the schematic using eeschema and make necessary wire connections. Assign a footprint to the resistor, run the ERC, generate the netlist and save the schematic. Open pcbnew and read the recently updated netlist. The resistor will appear in the upper left corner. Connect the resistor using tracks, run the DRC, and save the board. Follow this "Eeschema -> Generate netlist -> Pcbnew -> Read netlist" action for any updates to the board.  

## v1.1
### Schematic Devices and Ports

![](https://github.gatech.edu/storage/user/11399/files/0304ea8e-a4ed-11e6-97d5-07cf841bcd3b)

Here are the current components and their connections for the above schematic:

- U1: Arduino Nano
- U2: Real-Time Clock (RTC)
- U3: GPS
- U4: Analog-Digital Converter (ADC)
- P1: Ports for power (5V & GND) from voltage regulator
- P3: Connects ADC to PMOD-JA1 and RJ-45
- P4: Connects GPS to ZedBoard-JE
- P5: Connects Arduino to ZedBoard
- P6: Connects NFET circuit to PMOD-JA4 and Vcc
- P7: Connects relay to FPGA-power and 12V

Symbols for components U1 and U4 were imported from libraries found [here] (http://www.kicadlib.org). Components U2 and U3 were created using the Schematic Library Editor.

### Board Footprints

![](https://github.gatech.edu/storage/user/11399/files/03978376-a4ed-11e6-8e81-4f8999ce8e5a)

Above is the final version of the PCB layout for the version 1.1 design. There are three mounting holes (labeled as "1pin") for variable screwing onto the mounting plate. The NFET circuit uses an NPN transistor, surface mount resistors, and an NFET transitor. The relay circuit also uses surface mount resistors, a diode, and an NPN transistor. The connection pins (P1-P7) are located on the South and East ends of the board so that the PCB can be easily mounted to one of the corners of the sensor node box. 