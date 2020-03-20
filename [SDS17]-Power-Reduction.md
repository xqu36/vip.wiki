> __Related pages:__

> [SAMD Core Power Reduction Issues](https://github.com/arduino/ArduinoCore-samd/issues/142#issuecomment-223061918n)

> [RTC Zero SAMD Core Library](https://github.com/arduino-libraries/RTCZero/blob/master/examples/SleepRTCAlarm/SleepRTCAlarm.ino)

> [ATMEL Power Reduction Application Note](http://www.atmel.com/Images/Atmel-42248-SAM-D20-Power-Measurements_ApplicationNote_AT04188.pdf)

> [Fixing Sleep Mode External Interrupts](https://borkedlabs.com/blog/2014/06-28-asf-samd20samd21-external-interrupts-in-standby-and-the-side-effect-of-debugging/)

### SAMD21 Power reduction

##### Sleep Mode

Using the LowPower Arduino libraries, the device can be placed into a sleep mode which will significantly reduce the power drain of the SAMD21 board. The unit uses registry entries to determine the mode of sleep to enter, and then uses the _WFI command to enter the wait for interrupt state. 

```
  USB->DEVICE.CTRLA.reg &= ~USB_CTRLA_ENABLE; // Disable USB
  SCB->SCR |= SCB_SCR_SLEEPDEEP_Msk; // Set sleep mode bit.
  __WFI();
```

This sets the USB device off, which prevents interrupts from the USB serial, the registry entry to deep sleep mode, and then disables the device until an interrupt is called. For the prototype design of the wireless sensor node, the on board RTC device is used to set and call an interrupt after a set amount of time. The OCR clock, registry, and configuration settings can all be set manually, or the RTCZero library can be used which performs all this setup and enables the 8MHz on board clock. 

After importing the library into the sketch, the RTC is set using the battery backed RTC on the GPS unit, and the time that will be used for the alarm is calculated taking into consideration minute, hour, and day roll overs.

```
int nextWakeupSec = rtc.getSeconds();
  int nextWakeupMinute = rtc.getMinutes();
  int nextWakeupHour = rtc.getHours();
  nextWakeupSec = (nextWakeupSec + sleepSec);
  if ( (nextWakeupMinute == 59) && (nextWakeupSec >= 60) )
  {
    nextWakeupHour = (nextWakeupHour + 1) % 24;
    nextWakeupMinute = 0;
  }
  else if ( nextWakeupSec >= 60 )
  {
    nextWakeupMinute = (nextWakeupMinute + 1) % 60;
  }
  nextWakeupSec = nextWakeupSec % 60;
```

Then the alarm is setup, and the preferred function is attached to the interrupt.

```
  rtc.setAlarmTime(nextWakeupHour, nextWakeupMinute, nextWakeupSec);
  rtc.enableAlarm(rtc.MATCH_HHMMSS);
  rtc.attachInterrupt(wakeUp);
```

To further reduce the power consumption of the MCU device, the ATMEL application note listed above gives an excellent breakdown of all the possible ways to achieve lowest power consumption. Some of them have already been applied to the ino code, including deactivating the unused clocks and voltage regulator during sleep modes. This information is set during the setup function of the ino code.

```
  SYSCTRL->VREG.bit.RUNSTDBY = 0;
  SYSCTRL->DFLLCTRL.bit.RUNSTDBY = 0;
  SYSCTRL->XOSC32K.bit.RUNSTDBY = 1;
  SYSCTRL->XOSC32K.bit.ONDEMAND = 0;
```
Setting the ONDEMAND bits to 0 for the available clocks prevents the devices attached to pins using those clocks from requesting use of the clock prior to sleeping and creating power leakage.

##### Device Shutdown

The SD card, BLE, and GPS devices are all connected directly to the 3.3v rail, and not to one of the GPIO pins of the MCU. If the SD card is powered down the unit will need to be reinitialized before the system will be able to write to the SD card again. The initialization sequence occurs in the setup loop, and therefore the SD card should remain powered on even during power down states. The unit draws less than 1mA, and therefore is not a large power consumer, but turning it off in future designs is optimal.

The BLE and GPS draw too much current to be powered directly from one of the GPIO pins, and therefore must be powered directly from the power source. To deactivate these devices, a output pin is connected to the base of a NPN BJT, which disconnects the device from the power source. More information and setup diagrams can be found on the hardware and devices page. 

##### Voltage Reduction

Reducing the input voltage of the system from 5v to 3.3v saves on total power consumption, and allows the 3.3v devices to be connected directly into the power source without the use of a voltage regulator in the prototype design. In order to run the SAMD21 on 3.3v the Vcc pin should be used as an input pin. This requires no setup, just that the Vcc pin be connected to the power source. However, **any voltage over 3.63v connected to the Vcc pin will damage the MCU.**

##### Current Testing

Current testing has been successful in using the sleep mode to reduce the power consumption to 3mA while powered down for the mcu board only. This measurement was taken using tools that are accurate only to 1mA. This power draw includes disconnecting the power LED, as well shutting off most of the pin power pads.


