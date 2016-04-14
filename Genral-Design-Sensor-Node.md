## Table of Contents ##

This is an overview of the physical considerations for constructing a senor node

1. [Box Considerations](General-Design-Sensor-Node#box-considerations)
 2. [3D Printing](General-Design-Sensor-Node#3D-printing)
  3. [Commercial Box](General-Design-Sensor-Node#commercial-box)
   4. [Construction of Box](

## Box Considerations ##

At the most basic level the box for the sensor node needs to be:

* Weatherproof
* Spacious
* Functional
* Aesthetically Pleasing (optional)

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

