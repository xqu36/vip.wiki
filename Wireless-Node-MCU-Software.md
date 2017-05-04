## SAMD21 Microcontroller

The SAMD21 Mini Breakout is an ARM M0 based device with more memory and communication capability than the Arduino based boards that have been used as part of the VIP course. For the initial prototype device, 22% of the memory space, and all of the pins except for All of the hardware specifications can be found [in the datasheet](https://cdn.sparkfun.com/datasheets/Dev/Arduino/Boards/Atmel-42181-SAM-D21_Datasheet.pdf). 

When preparing to use the MCU to recreate this project, or for other projects, first setup the programming IDE of your choice. The information and instructions detailed here is based on using the Arduino IDE, but the ATMEL Studio, Keil, or other suites which support ARM architecture should also be usable.

If following this guide, start by following the Arduino IDE setup instructions, install the listed libraries, adjust the configuration files, and load the board with the following code. If you do not setup the configuration files first, then the board will load with the incorrect setup and fail to work correctly.

### Arduino IDE Software Setup

Spark fun has an excellent write up regarding setting up the Arduino IDE to use the SAMD21 Mini breakout located [here](https://learn.sparkfun.com/tutorials/samd21-minidev-breakout-hookup-guide/setting-up-arduino). The only issue to highlight in addition to the information in this guide is the frequency of the IDE not successfully writing to the board. 

Normally when writing to the board, it takes multiple attempts to program, however if after four or five tries an error continues to occur, there is most likely another issue. Some of the items that prevented writing to the board include any terminal actively accessing the board, having multiple sketches open at the same time, or the board not entering the programming state. If the board does not enter the programming state, indicated by the blue and yellow LED lights remaining consistently on, double tap the reset button in quick succession to manually enter the state.

If the board has already been programmed with a sketch which disables the USB function of the board, which is the case in most of the released versions of the low power code, programming mode will have to be entered manually, as the IDE can't send a successful change signal.

### Settings and Configuration Changes

### Program States 

There are three main states in which the sensor will transition: sleep, collection, transmission. After the system initializes, the unit will enter the collection state with GPS active. After performing a collection cycle, the unit transitions into a sleep state waiting for a system interrupt. The final state is the transmission state which is activated once the blue tooth has a connection. After sending data, the unit falls back into the sleep state, and resumes the collection-sleep state cycle.

#### Collection State

The collection phase occurs in two sub-states. During the initial collection phase, the GPS remains powered even through the sleep phase to allow for the device to obtain a satellite fix. Incoming data is collected from the GPS device for approximately two seconds to allow for a full set of data to be buffered. After exiting the initial loop, the information is parsed, and the additional sensor data is collected.

Once the GPS has achieved a fix, the processor compares it's on-board RTC system time with the battery powered RTC, and begins to check for movement during each collection cycle. If motion is not detected for a given set of up cycles, the GPS will be powered down, and the data will be recorded into the RTC. Additionally, if the fix takes too long to obtain, the system will trigger the GPS timeout function, which will turn the GPS off for a set amount of time before attempting to obtain a fix again. The time settings can be controlled by the definitions at the beginning of the code.

````
#define GPS_CYCLE_COUNT   4  // total number of cycles of active gps and no movement before GPS is deactivated.
#define GPS_TIMEOUT_COUNT 10 // Total number of cycles with GPS unable to fix before being turned off for 1 hour.
````

The GPS off collection state preforms all of the same tasks except for polling the GPS unit. If a fix was obtained, the previously collected latitude and longitude is displayed and saved along side the new collection data during each polling period. The GPS off collection state saves on power by both disabling the GPS device, and taking less time to complete a collection cycle. However, a short half second delay is added to the beginning of the while loop to allow for all the devices to reactivate after powering on.

After collecting all sensor data, the collection state saves the information onto the SD card in a text file format. Two modes of data organization is available. For easy transfer into the Tech Cities database, the default mode is to save in a comma separated value format, however in "verbose" mode the data is saved into a easier to read format with the data values labeled accordingly. 




#### Sleep State

While in the sleep state, unless an outside interrupt occurs, the system RTC is programmed to interrupt the device at the chosen polling rate, by default 60 seconds. The napTime() function controls the sleep settings, while the wakeUp() function controls any processes that run immediately after exiting sleep.

```
void wakeUp()
{
  USB->DEVICE.CTRLA.reg |= USB_CTRLA_ENABLE; // Enable USB
  SerialUSB.println("");
  SerialUSB.println("Exiting Sleep Mode.");
  SerialUSB.println("");
  //digitalWrite(TX_LED, HIGH); // Set LED Off.
  //digitalWrite(GPS_Power, HIGH); // GPS on.
  digitalWrite(BLE_Power, HIGH); // BLE on.
  rtc.disableAlarm();
}

// Controllable sleep function. Set with number of seconds that needs to be slept.
void napTime(byte sleepSec) {
  //digitalWrite(TX_LED, LOW); // Set LED On.
  
  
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
  SerialUSB.print("Wakeup on .. ");
  SerialUSB.print(nextWakeupHour); SerialUSB.print(':');
  SerialUSB.print(nextWakeupMinute); SerialUSB.print(':');;
  SerialUSB.print(nextWakeupSec);
  SerialUSB.println("");
  rtc.setAlarmTime(nextWakeupHour, nextWakeupMinute, nextWakeupSec);
  rtc.enableAlarm(rtc.MATCH_HHMMSS);
  rtc.attachInterrupt(wakeUp);
  delay(50);
  SerialUSB.print("Time: ");
  SerialUSB.print(rtc.getHours()); SerialUSB.print(':');
  SerialUSB.print(rtc.getMinutes()); SerialUSB.print(':');
  SerialUSB.print(rtc.getSeconds());
  delay(50);
  SerialUSB.println("");
  SerialUSB.println("Entering Sleep Mode.");
  SerialUSB.println("");
  //rtc.standbyMode();
  USB->DEVICE.CTRLA.reg &= ~USB_CTRLA_ENABLE; // Disable USB
  SCB->SCR |= SCB_SCR_SLEEPDEEP_Msk; // Set sleep mode bit.
  __WFI();
}
```

the final two lines, ` SCB->SCR |= SCB_SCR_SLEEPDEEP_Msk; // Set sleep mode bit.` and `__WFI();` set the desired sleep mode to deep sleep, and then set the device to power down until an interrupt has been triggered. Because the GPS may be turned off during the sleep state, the internal RTC is initially set according to the battery backed RTC, and then used as the wake up timer.

Immediately after the interrupt is triggered, the wakeUp() function reactivated the BLE device, and USB port, then disables the alarm interrupt before the program reenters the main loop collection cycle.



***

> [SAMD21 Controller INO Code](https://github.gatech.edu/llerner3/vip/blob/VIP_Spring2017/wirelessLowPowerNode/samd21_setup_4_19_3mA_sleep/samd21_setup_4_19_3mA_sleep.ino)

> []()


