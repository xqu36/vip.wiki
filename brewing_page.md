##### Table of Contents

[1]: howtobrew.com
[2]: http://braukaiser.com/wiki/index.php?title=Braukaiser.com
[3]: http://www.milkthefunk.com/wiki/Main_Page

1. [The Brewing Process         ](#the-brewing-process)                               
1. [Brewery Control System Overview   ](#brewery-control-system-overview)   
1. [Routines             ](#routines)                         

## The Brewing Process

Most of the Brewing Process text in this wiki is taken from John Palmer's How to Brew Website.  If you want to explore more about the beer making process check out his [site][1].  If you want a more advanced look at the brewing process, check out the [braukaiser wiki][2].  If you are hyper curious [The Milk the Funk Wiki][3] is one of the best wiki's on the web when it comes to mixed fermentation beer and has contributors from many scientific backgrounds.  

The 5 main steps of the brewing process are:

1. Mashing: Malted barley is soaked in hot water to release the malt sugars.

![](https://github.gatech.edu/sbainbridge3/vip/blob/master/wiki/images/mashing.jpeg)

2. Boiling: The malt sugar solution is boiled with Hops for seasoning.

![](https://github.gatech.edu/sbainbridge3/vip/blob/master/wiki/images/boiling.jpeg)

3. Knock out: The solution is cooled and yeast is added to begin fermentation.

![](https://github.gatech.edu/sbainbridge3/vip/blob/master/wiki/images/chilling.jpg)

4. Fermentation: The yeast ferments the sugars, releasing CO2 and ethyl alcohol.

![](https://github.gatech.edu/sbainbridge3/vip/blob/master/wiki/images/fermentation.jpeg)

5. Packaging: When the main fermentation is complete, the beer is bottled with a little bit of added sugar to provide the carbonation.

![](https://github.gatech.edu/sbainbridge3/vip/blob/master/wiki/images/bottling.jpeg)

We will be creating a process controller to control steps 1-3 above.  

Step 1:
Mashing is the brewer's term for the hot water steeping process which hydrates the barley, activates the malt enzymes, and converts the grain starches into fermentable sugars.  It is the step in which enzymes are activated with specific temperatures to convert the starches present from the malt into sugar.  Different enzymes are activated at different temperatures, therefore maintaining the mash temperature and increasing the temperature in steps are all important.  If you would like to learn more about the science behind mashing, check out [John Palmer's mash allegory](http://howtobrew.com/book/section-3/how-the-mash-works/an-allegory) and read through chapter 14 to learn more about mash chemistry.  Once the starches are converted into sugars, we want to rinse all the sugars out of the grain with hot water.  This step helps maximize our efficiency of the system by comes  extracting all the sugars present in the grain.  This intermediate step between 1 and 2 is called lautering.  This step contains mashout, lautering, and sparging.  You can read more about the aspects of lautering [here](http://howtobrew.com/book/section-3/getting-the-wort-out-lautering/aspects-of-lautering).  

Step 2: Boiling serves a couple purposed in beer production.  The boil is needed to sterilize the wort, stop enzymatic activity, increase the gravity or sugar concentration of the wort, isomerize hop acids from the hops, coagulate and subsequently precipitate proteinaceous matter (trub, prounounced "troob" like "food"), and precipitate volatile constituents of wort primarily s-methly methionine (SMM) a precursor to dimethyl sulfide or DMS - which smells and tastes like cooked corn.  I love [Chicha](https://en.wikipedia.org/wiki/Chicha#Etymology_and_related_phrases), however we do not want those flavors in beer. 

Step 3: Knock out: The wort from the boil is cooled to a temperature that yeast can Live Long and Prosper \V/ and yeast is pitched. 



## Brewery Control System Overview

![](https://github.gatech.edu/sbainbridge3/vip/blob/master/wiki/images/brew_system.png)

There are many different ways to produce wort, but they all execute the same process highlighted in steps 1-3 in the [The Brewing Process Section](#the-brewing-process).  A discussion on different brewing systems philosophies are outside the scope of this wiki, but if you would like to read more about the different ways to control mash temperature on a homebrew level, check out [Beersmith's Writeup on Recirculating Infusion Mash Systems for Beer](https://beersmith.com/blog/2011/08/11/rims-and-herms-recirculating-infusion-mash-systems-for-beer/).

The process we will be using is a Heat Exchange Recirculating Mash System or HERMs for short. With a HERMS setup a heat exchanger is immersed in the Hot Liquor Tank (HLT) and a pump circulates wort from the mash tun through the heat exchanger then back into the mash to maintain the mash temperature. 



## Routines

### Control Everything
**Function**: This routine will control all pumps, temperature settings, timers, valves, and heating elements/gas valves each assigned with its respective on/off switch.  This allows the user manual control over all outputs discussed in the following routines.  This routine should be developed first.  Later we can add functionality (maybe via a dropdown menu in the UI) to run the following routines.  

**Inputs**:

 * Possible flow meter input to determine water level in HLT
 * Possible float switch to determine water level in HLT
 * Temperature sensor input from the HLT
 * Temperature sensor input from Mash Tun
 * Temperature sensor input from BK
 * Temperature sensor input from chiller wort out
 * Temperature sensor input from chiller water in
 * User specified HLT set temperature
 * User specified Mash Tun set temperature
 * User specified BK set temperature
 * User specified POWER%/PID control of heating element
 * User specified gas valve ON/OFF


**Outputs**:

 * HLT gas valve/heating element ON/PID(PWM duty cycle)/POWER%(PWM duty cycle)/OFF control signal output until desired temp is reached
 * BK gas valve/heating element ON/PID(PWM duty cycle)/POWER%(PWM duty cycle)/OFF control signal output until desired temp is reached
 * User controlled water pump ON/OFF control signal output
 * User controlled wort pump ON/OFF control signal output 
 * Alarm Output


### HLT Fill and Heat

**Function**: This routine fills the HLT with water via the water pump to a user specified level and heats the water to a user specified mash in temperature.  The water is heated with a [VR8300A4508](https://www.supplyhouse.com/Honeywell-VR8300A4508-Standard-Dual-Standing-Pilot-Gas-Valve-3-4-x-3-4-11593000-p) pilot gas valve. 

**Inputs**:

 * Possible flow meter input to determine water level in HLT
 * Possible float switch to determine water level in HLT
 * Temperature sensor input from the HLT
 * User specified HLT temperature

**Outputs**:

 * Gas valve on control signal output until desired temp is reached
 * Water pump on control signal output until water level is reached
 * Alarm Output

### Mash In
**Function**: This routine enables the water pump and empties the water from the HLT and fills the mash tun with hot water to a specified level.  The brewer will then add grain to the mash to "hit" his/her specified mash in temperature.  One the Mash In water volume is reached, this routine then fills the HLT again with water to cover the stainless coil in the HLT used in the mash step.

**Inputs**:

 * Possible flow meter input to determine water level in Mash Tun/HLT
 * Possible float switch to determine water level in Mash Tun/HLT

**Outputs**:

 * Gas valve on control signal output until desired temp of HLT is reached
 * Water pump on control signal output until water level is reached in Mash, then HLT
 * Alarm output

### Mash/Mash Out

![mash](https://github.gatech.edu/sbainbridge3/vip/blob/master/wiki/images/brew_system_mash.png)

**Function**: Once the mash temperature is met, this routine starts a timer based on a user specified time value.  The time value dictates the duration of the mashing process.  This routine then circulates the mash water from the grain bed through the HLT temperature coil and back into the mash tun via a sparge arm to maintain a user specified mash temperature.  The wort is circulated with the water pump which this routine controls.  The temperature coil in the HLT sits in a hot water bath with a user specified temperature.  The wort flows through the coil and is indirectly heated by the hot water.  The wort is then returned to the mash until the mash set point temperature is reached.   

Once the timer expires, the mash temperature is increased to the user set mash out temperature value by circulating the pump through the HLT coil.  The HLT temperature can also be increased at this time with the user set mash out temperature value.  Once the mash temp is reached the user set mash out step timer value starts.

**Inputs**:

 * Temperature sensor input from the MLT and HLT
 * User set mash step timer value
 * User set mash out step timer value
 * User set mash temperature value
 * User set mash out temperature value
 * User set HLT temperature value for mash step
 * User set HLT temperature value for mashout step
 * Alarm output

**Outputs**:

 * Gas valve on control signal output until desired temp is reached in HLT and then maintain temp
 * Water pump on control signal output until mash temp is reached, then maintain mash temp
 
### Sparge

![sparge](https://github.gatech.edu/sbainbridge3/vip/blob/master/wiki/images/brew_system_sparge.png)

**Function**: This routine turns on the wort pump to fill the brew kettle with wort from the mash tun.  Simultaneously, water at 170F is sprinkled on top of the mash tun by with the water pumping from the HLT through the water pump and into an adjustable sparge arm outfitted with a float switch.  The sparge arm sprinkles the water.  The float switch on the sparge arm ensures the level above the grain bed is around 2".  

**Inputs**:

 * Possible flow meter input to determine water level in the boil kettle
 * Float switch to determine sparge water level in Mash Tun
 * Temperature sensor input from the HLT
 * User set temperature for the HLT

**Outputs**:

 * Gas valve on control signal output until desired temp of HLT is reached
 * Water pump on control signal output until water level is reached in Mash, then HLT
 * Alarm output

### Boil/Whirlpool

![](https://github.gatech.edu/sbainbridge3/vip/blob/master/wiki/images/brew_system_boil.png)

**Function**: This step maintains a rolling boil with a automatic gas valve.  A user set timer is employed for the different hop additions along with total time remaining in the boil.  Once a time value for a hop addition is reached, the alarm sounds and the brewer adds the appropriate dosage of hops to the boil at that time. Once the boil is complete, the user set whirlpool value is loaded and the wort pump is enabled.  

![](https://github.gatech.edu/sbainbridge3/vip/blob/master/wiki/images/brew_system_whirlpool.png)

As shown in the image above, the pump will pump the wort out of the boil kettle and back into a tangential input to the boil kettle to create a whirlpool.  During this time, all the solids of the boil (trub) are forced into the middle of the boil kettle in order to separate them from the wort.  

**Inputs**:
 * User set hop addition time values
 * User set total boil time length value
 * Boil kettle temperature sensor input
 * User set total whirlpool time length value
 
**Outputs**:
 * Wort Pump Control Value Output
 * Alarm output

### Knock out/Chill

![](https://github.gatech.edu/sbainbridge3/vip/blob/master/wiki/images/brew_system_chill.png)

**Function**: Once the whirlpool is finished, the liquid is drawn from the side of the kettle, leaving most of the solids in the middle behind.  The liquid then passes through a heat exchanger that has water passing through it.  The water and the wort pass by each other in opposite directions and are separated by many thin metal plates.  The temperature is taken at the input of the water inlet and the output of the wort outlet. 

**Inputs**:
 * Heat exchanger water input temperature
 * Heat exchanger wort output temperature

**Outputs**:
 * Wort Pump Control Value Output

