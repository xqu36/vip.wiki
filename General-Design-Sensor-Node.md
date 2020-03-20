## Table of Contents ##

This is an overview of the physical considerations for constructing a senor node

1. [Box Considerations](General-Design-Sensor-Node#box-considerations)
    1. [3D Printing](General-Design-Sensor-Node#3d-printing)
    2. [Working in Solid works](General-Design-Sensor-Node#working-in-solid-works)
    3. [Commercial Box](General-Design-Sensor-Node#commercial-box)
    4. [Construction of Box](construction-of-box)

2. [Power Considerations](General-Design-Sensor-Node#power-systems)
    1. [Power Supply](General-Design-Sensor-Node#power-supply)
    2. [Power Regulator](General-Design-Sensor-Node#power-regulator)
    3. [Power Relay](General-Design-Sensor-Node#power-relay)

## Box Considerations ##

At the most basic level the box for the sensor node needs to be:

* Weatherproof
* Spacious
* Functional
* Aesthetically Pleasing (optional)

The parts mentioned throughout this wiki page are either listed within the text, or on the [parts_list](https://github.gatech.edu/llerner3/vip/wiki/parts_list) page.

## 3D Printing ##

The original goal was to construct a 3-D printed case to house the sensor node. However upon investigation, this was not found to be an optimal solution. One of the main reasons for this was that fused deposition modeling is believed to leave cracks where water can seep into. There are ways to work around this issue, but it did not seem to be much cheaper or easier to go this route. 

This next led to the idea of producing a design with 3D parts added on for aesthetic purposes, such as the figures below. 

Source: https://i.materialise.com/blog/how-to-design-a-raspberry-pi-case-for-3d-printing

![pi04](https://github.gatech.edu/github-enterprise-assets/0000/5026/0000/0877/1bbc2744-d0b4-11e5-9853-4cb10446439f.jpg)

![pi02](https://github.gatech.edu/github-enterprise-assets/0000/5026/0000/0880/a54f3a1c-d0b6-11e5-9d95-84faa4047d45.jpg)

To this end, the group has started making Solid Works designs of honeycombs that can be 3D printed and then added to the case. 

For reference, here is a discussion about making a custom case for the zedboard and modeling it in a 3-D program.

http://zedboard.org/content/3d-model-zedboard

Under the mechanical drawings section of this link:

http://zedboard.org/support/documentation/1521

there is a 3-D model of the ZedBoard. This will be a good place to start going forward. When designing a case clearance is an important factor. Looking into it, for most materials, a clearance of about 0.4 mm seems appropriate for heat dissipation.

## Working in Solid Works  

For information about the very basics of solidworks, please check [here](https://www.solidworks.com/sw/resources/getting-started-with-solidworks.htm).
 
This semester, the team attempted to work on a 3-D printed model that we could attach to the zedboard to make the basic case look more appealing. 

Although the design is not finalized, here are some of the steps we took to produce an initial design. This [video](https://www.youtube.com/watch?v=oWwQa1FmMms) was extremely helpful.


## Commercial Box ##

To best find an off the shelf box to suit the project's needs, the following assumptions were drawn up:

The base Zedboard is 16 x 13.5 x 5.1 cm, we then added half an inch to each side to give extra room for the board and its I/O ports, finally we multiplied these dimensions by 1.5 to come up with the minimum requirements for the box. 

Zedboard +.5 * 1.5

10.2 x 8.7 x 3 in (min height)
25.9 x 22.10 x 7.62 cm

The team then searched for boxes around these dimensions to find the best price and fit. When searching for electronics enclosures, it is important to consider the environment that they will be in. The boxes are given a [NEMA](https://en.wikipedia.org/wiki/NEMA_enclosure_types) rating based on what conditions they will remain dry in. Anything added or mounted to the box must then be considered for how it will effect this rating. 

The basic list of requirements we have determined for an enclosure and the solutions we have proposed are:

* [Box](https://www.polycase.com/yq-100804)
* Electronics Mounting Panel- $12-15
* [Cable Glands](http://www.polycase.com/cg-30) - $1.88 ea
* [Passive Vent](http://www.polycase.com/ua-006) - $3.32 ea
* [Mounting to Pole] (http://www.amazon.com/Allied-Moulded-AMPOLEMNT8-Ultraline-Enclosures/dp/B00CR90JC6/ref=sr_1_3?s=industrial&ie=UTF8&qid=1456423476&sr=1-3&keywords=Steel+Pole+Mount+Bracket+Kit+for+Electronics+Enclosure)


For reference to what gauge wire will fit through the cable glands, please refer to [this](http://www.polycase.com/uploads/149011441036949.pdf) and [this](https://www.tedpella.com/company_html/wire-gauge-vs-dia.htm) 

Here is the final parts [list](https://github.gatech.edu/llerner3/vip/wiki/parts_list).

## Construction of Box ##

We began by attaching the zedboard to the electronics mounting plate, making sure that the SD port had enough clearance that replacing it would not be a challenge if doing it while it is mounted 10 ft in the air. This also leaves space at the bottom of the mounting plate for the power circuits. After the initial mounting of the plate, it was determined that we needed to move it over half an inch as the power adaptor needed more room. The bit needed to drill through the plate is 9/16. Here is the final mounted position:

<img src="https://github.gatech.edu/storage/user/5026/files/2a24900e-07bf-11e6-9409-47899e26caef" width="400">

The next step is to attach the cable glands. As always when drilling a hole, clamp the material you are drilling and start with a smaller bit size and work your way up. These are the two bits that best fit M12 in standard. If you use the smaller one, you will need to tap the hole. Using the larger, you will need to apply a sealant.

<img src="https://github.gatech.edu/storage/user/5026/files/a89c9d82-0300-11e6-9c05-54d6f23e8835" width="400">

When sealing any holes in the case it is important to seal them with a waterproof barrier. I was very generous with my usage of silicone.

<img src="https://github.gatech.edu/storage/user/5026/files/274f77d6-07bf-11e6-81cd-84d3f3128f6f" width="400">

<img src="https://github.gatech.edu/storage/user/5026/files/27c68416-07bf-11e6-860c-1a5168732be0" width="400">

After attaching the cable glands, wipe any excess sealer off and allow to dry for at least 24 hours.

Following the cable glands, we then moved on to the power supply. There are a range of bit sizes that will work on the holes in the power supply case, but this is what we went with. Below are pictures of the process.

<img src="https://github.gatech.edu/storage/user/5026/files/27155452-07bf-11e6-93f8-ca09f51ce5b6" width="400">

<img src="https://github.gatech.edu/storage/user/5026/files/26266a5e-07bf-11e6-92d3-0a54c34446ae" width="400">

<img src="https://github.gatech.edu/storage/user/5026/files/27879aa8-07bf-11e6-89d7-042e8f3cb29c" width="400">

<img src="https://github.gatech.edu/storage/user/5026/files/26abf6ec-07bf-11e6-95e2-9e847b3f6c29" width="400">

<img src="https://github.gatech.edu/storage/user/5026/files/266ff44e-07bf-11e6-81fb-6c8e60736f6f" width="400">

<img src="https://github.gatech.edu/storage/user/5026/files/cb2f9e10-07c1-11e6-923d-fdcec6a71761" width="400">

<img src="https://github.gatech.edu/storage/user/5026/files/a871cbe8-0300-11e6-9127-3f98d99a3f60" width="400">

An example of the above referenced waterproof sealer.

<img src="https://github.gatech.edu/storage/user/5026/files/a803a9e2-0300-11e6-872b-1128fcbf73d8" width="400">

An almost complete box!

<img src="https://github.gatech.edu/storage/user/5026/files/a8352206-0300-11e6-90a0-9339407e2b51" width="400">

The final step in modifying the case is to add in holes for the vents. The shop didn't have the correct size drills for an M20 hole, which is between a 25/32 or 51/64 in standard. To drill the hole, I started with a 9/16 spade bit. In hindsight, I should have gone ahead and chosen a larger one as it is very difficult/impossible to expand a hole with a spade bit. I then attempted to use a stepper bit combined with a burr remover, pictured below. This resulted in a too large hole for the vent on the first attempt and a more accurate one on the second. It should not effect the waterproofness of the box as the silicone seal should prevent any water from leaking in. 

<img src="https://github.gatech.edu/storage/user/5026/files/2942f87e-07bf-11e6-9ddf-65de0bfb1d23" width="400">

Here you can see the vents added to the box in the lower right corner of the photo.

<img src="https://github.gatech.edu/storage/user/5026/files/29b617e6-07bf-11e6-85e1-4092fe9ac309" width="400">

After the modifications to the box are in place, the next step is building the circuit for the feedback system and constructing the cable interface. 

The connection to the auxiliary box is through a cat5 cable. The cable coming from the main box will be short as it will connect to a waterproof junction. Using the same setup on the Aux box will allow the intermediary cord to be expandable to fit the needs of the site. On the inside of the box, the cable head is clipped and the individual wires are fitted with male header pins. This will allow the 8 cables to connect to separate areas in the board and will allow them to be removable and adjustable.

Here is the tool that you will need to use to attach the pins to the cat5 cables. For information on how to use the tool, see the staff in the senior design lab or try [this](https://www.google.com/search?q=molex+use&rlz=1C1CHFX_enUS580US581&oq=molex+use&aqs=chrome..69i57j0l5.2711j0j7&sourceid=chrome&ie=UTF-8#q=how+to+make+a+molex+connector&tbm=vid).

<img src="https://github.gatech.edu/storage/user/5026/files/a3d726ec-0b97-11e6-972c-5cbc567321e9" width="400">

The lab ran out of single pin connectors, so I just used larger ones. Make sure to pass the cord inside the box before you start placing these connectors on the cord.

<img src="https://github.gatech.edu/storage/user/5026/files/a5ed076c-0b97-11e6-8225-484900b96dfd" width="400">

##Power Systems##

The power systems for the sensor node consists of the power supply, the power regulator, and the power relay. The power supply used during initial deployment provides 12V DC power up to 60W. This supply is used to provide power to all of the devices, and is used to directly power the feedback system which requires 12V power, with a much more significant current draw than the rest of the node. The power regulator reduces the 12V of the power supply to 5V, which is required by the ZedBoard itself, as well as some of the sensors and auxiliary systems. Finally, the power relay circuit is used to power and control the feedback system. The relay is needed as the current draw can be high depending on the feedback method used, and the circuit is required to control the power using the much smaller 3.3V provided by the ZedBoard GPIO Out. Because of the options and complexity involved in the setup of the feedback systems, they are covered on the [Feedback System](Feedback-System) page.

### Power Supply ###

The power supply used for the initial release is the [AspenTek 12v 60watts Low Voltage Waterproof Power Supply](http://www.amazon.com/AspenTek-60watts-Voltage-Waterproof-Transformer/dp/B00HHYDU4K). This power supply provides the needed 12V DC required to operate the EL Wire feedback system used during this release. Additionally, this supply should allow for expansion into the desired LED strip feedback at a later date. 

<img src="https://github.gatech.edu/storage/user/5023/files/30b9c700-0ade-11e6-8587-d99a6fdbed44" width="400">

Due to the size and component limitations of the sensor node enclosure, heat production, and access to the external power lines, it was decided to place the power supply on the outside of the enclosure. This required a weather proof supply, as well as modifications to the enclosure. With the power unit on the outside, the leads are threaded inside the case using a water resistance attachment.


<img src="https://github.gatech.edu/storage/user/5023/files/32f02d70-0ade-11e6-9b39-a03f4989d35e" width="400">

Shown above are the connections that will be fed through the attachment, and then soldered onto a permanent PCB inside the box. The blue line is ground, and the brown line is the positive voltage. For the initial deployment, the two vertical rails of the PCB were set to 5V and common ground, as those are the two connections used most in the system. One of the shorter 5 pin rows can be set to 12V, as the only system which will need higher voltage will be the feedback. 

<img src="https://github.gatech.edu/storage/user/5026/files/b53b22a8-0b97-11e6-9380-04c03466e0dc" width="400">

The ZedBoard requires a 5V barrel jack connection. The 5V DC from the regulator output can be used, but the connection will need to be made in the ring adapter. The cylinder connection uses a outer ring is for the ground connection, and is connected by the longer of the two jack connections. The inner ring, which is the shorter of the two connections, should be attached to the 5V rail.

<img src="https://github.gatech.edu/storage/user/5023/files/30e771ae-0adf-11e6-81ed-46fb0ccb49fd" width="400">

Once the power cables have been connected to the barrel jack connector, the black protective sleeve can be slipped over the lines, and the wires soldered to the permanent PCB. The completed permanent PCB is located on the left side of the box below. Connected are the power supply, the voltage regulator, and the barrel jack connection for the ZedBoard.

<img src="https://github.gatech.edu/storage/user/5023/files/35430d76-0adf-11e6-831d-01736951ab8e" width="400">

### Power Regulator ###

The buck regulator reduces the output voltage of the 12V supply to 5V. The regulator used for the initial deployment is the Pololu Step-Down Voltage Regulator. This regulator is useful as it has the capability to reduce the voltage to 5V, or 3.3V by use of a jumper to connect the two contacts in the center of the board. The input side is marked with Vin, and the output is marked with Vout. The Vout will be the reduced voltage, and both ground connections should be attached to common.

![voltage_regulator](https://github.gatech.edu/storage/user/5023/files/c0121036-0bd5-11e6-8aee-5478c0944036)

Above is the Pololu Buck Regulator. The square and circle pins on the edges of the circuit are the in and out pins, which are indicated on the bottom of the board. The two circular holes in the center of the board are the 3.3V jumper contacts. Below is the diagram for the circuit including the 12V and 5V nodes. 

![power regulator circuit](https://github.gatech.edu/storage/user/5023/files/8a34bba2-0b1d-11e6-9762-5c8937636d71)



### Power Relay ###

Detailed information about the power relay circuit is available on the [Feedback System](Feedback-System) page.


## Remaining Issues ##

QSPI Boot (U-BOOT on QSPI) #78
LED Feedback System #77
AXI Streaming FIFO #75,#74,#73
Mounting Structure #68