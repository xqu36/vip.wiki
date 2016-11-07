# Table of Contents

1. Overview

2. [Adafruit Fona](3G-Integration#Adafruit-Fona)
 3. [Important Notes](3G-Integration#Important-Notes)
 4. [Pinout Explanations](3G-Integration#Pinout-Explanations)
 5. [References and Downloads](3G-Integration#References-and-Downloads)

3. [ATT IOT](3G-Integration#ATT-IOT)

# Overview ##

We are motivated to have 3G in the sensor nodes as a backup for situations where we do not have access to a wired internet connection or a wireless network. Adding a 3G module will also allow us to send and receive SMS messages, which is an avenue to make the boxes interactive with the public, to get status updates on the box, etc. If we chose to go with the FONA and decide to add a speaker, it would enable us to communicate with the installer. 

**Definitions**

[GPRS](https://en.wikipedia.org/wiki/General_Packet_Radio_Service) - General packet radio service is a packet oriented mobile data service on the 2G and 3G cellular communication system's global system for mobile communications. Supports IP (internet protocol) and PPP (Point to Point Protocol). 

[GSM](https://en.wikipedia.org/wiki/GSM) - Global system for mobile communications is a a standard for describing theprotocols that transmit mobile voice and data services.

# Adafruit Fona

**[The GitHub Libraries for the FONA](https://github.com/adafruit/Adafruit_FONA)**

The [Adafruit Fona](https://www.adafruit.com/?q=fona&) comes in a 2G and 3G version. Currently we only have 2G cards, but both 2G and 3G versions, therefore until we receive 3G cards there is no appreciable benefit for using the 3G version as it has less support from Adafruit. The fona cellular shields that we use have capabilities for GPS and an all-in-one cellular phone module with that lets you add location-tracking, voice, text, SMS and data. If using a fona with the node, there is no need for the secondary GPS unit that is currently on board. The FONA is powered by the external Lipoly battery and will not operate without one attached no matter if it is being charged by the USB Cable. Has the capabilities for an external mic and speakers. 

### Important Notes

You will have to solder the pins onto the FONA. Follow [this](https://learn.adafruit.com/adafruit-fona-3g-cellular-gps-breakout/assembly) guide for tips on assembling the unit. For how to solder, read this [link](https://learn.sparkfun.com/tutorials/how-to-solder---through-hole-soldering).

**You will also need some required & recommended accessories to make FONA 3G work. These are not included!**

* [SIM Card](https://learn.adafruit.com/assets/27326) - A 2G or 3G Mini SIM card
* [Lipoly Battery](https://www.adafruit.com/product/258) - 500mAh or larger
* MicroUSB cable for charging the battery and communicating with the module over USB
* [External uFL GSM Antenna](https://www.adafruit.com/product/1858) - If you want to us an SMA antenna - a uFL to SMA [adapter cable](https://www.adafruit.com/product/851).
* [External Active GPS Antenna](https://www.adafruit.com/product/960) (needs a uFL to SMA adapter too) 
* TRRS 4-Pole Headset - Only if you are looking to make phone calls.

## Pin-out Explanations

* Insert Picture of Pinouts *

These pins are all 3-5V input safe and if they are an output, the logic level is whatever Vio is set to.

* Vio - THIS IS THE MOST IMPORTANT PIN! This is the pin that you MUST drive with an external voltage from 3V-5V to set the logic level converter. The converter also buffers the indicator LEDs so NOTHING will appear to work unless this pin is powered! You should set the voltage to whatever voltage your microcontroller uses for logic. A 5V micro (like Arduino) should have it be 5V, a 3V logic micro should set it to 3V.
* Key - This is also a super important pin (but not as important as Vio). This is the power on/off indicator. Its also tied to the button in the top left. Tie this pin to ground for 3 to 5 seconds to turn the module on or off. It's not a level signal so it isn't like "low is off, high is on" - instead you must pulse it for ~5 seconds to turn off/on. The module comes by default off. Tie this permanently to ground if you never want your micro to turn off the FONA for power saving
* 5V - this is the USB 5V from the microUSB connector when its in and powered. Good if you need to know when the microUSB is plugged in and/or want to recharge the battery from an external plug.
* PS - this is the Power Status pin. It is low when the module is off and high when the module has power. If you're using the Key button or pin, you can monitor this pad to see when the module's booted up. This is tied to the Pwr LED too.
* NS - this is the Network Status pin. It lights up/blinks to signal the current status of the module. This is also tied to the Net LED so for more detail see the LEDs section below.
* Reset - this is module hard reset pin. By default it has a high pull-up (module not in reset). If you absolutely got the module in a bad space, toggle this pin low for 100ms to perform a hard reset.
* RX & TX - OK now that I made you read all that you can actually use the UART pins. The module uses UART to send and receive commands and data. These pins are auto-baud so whatever baud rate you send "AT" after reset or boot is the baud rate is used. RX is into the module, TX is out of the module.
* RTSin - this is the hardware flow control pin. If you turn on flow control on the FONA you can use this pin to stop and start data transfer from the FONA 3G to your microcontroller
* CTSout - this is the hardware flow control pin. If you turn on flow control on the FONA you can use this pin to determine when the FONA 3G's serial buffer is full and you should stop and start data transfer to the FONA 3G from your microcontroller
* DTR - this is a hardware flow control pin, it can be used with the FONA 3G to hang up calls, control data/command mode for TCP/IP, ec.
* RI - this is the Ring Indicator. It is basically the 'interrupt' out pin from the module. It is by default high and can be configured to go low when a call is received. It can also be configured to go low when an SMS is received.
* SPK+ and - : This is for connecting an external 8 ohm speaker. The two pins are differential so they don't have output DC blocking capacitors. You cannot connect this to a stereo, powered speakers or other non-differential amplifier without adding a 100uF+ blocking cap in series to the + pin and then not using the - pin. Instead, your amp should use GND for the - reference
* MIC + and -: this is for connecting an external electret microphone, it will bias the mic with 2V. Most electrets will work just fine. No extra circuitry is required for the mic such as a biaser or amplifier, just wire it up directly!

## References and Downloads

>[These](https://learn.adafruit.com/adafruit-fona-3g-cellular-gps-breakout/downloads) are the datasheets for the cell module on the FONA 3G along with schematics etc.

>[Here](https://learn.adafruit.com/adafruit-fona-3g-cellular-gps-breakout/faqs) are the FAQ's for this unit.

# ATT IOT

