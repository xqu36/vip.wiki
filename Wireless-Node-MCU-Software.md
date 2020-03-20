## SAMD21 Microcontroller

The SAMD21 Mini Breakout is an ARM M0 based device with more memory and communication capability than the Arduino based boards that have been used as part of the VIP course. For the initial prototype device, 22% of the memory space, and all of the pins except for All of the hardware specifications can be found [in the datasheet](https://cdn.sparkfun.com/datasheets/Dev/Arduino/Boards/Atmel-42181-SAM-D21_Datasheet.pdf). 

When preparing to use the MCU to recreate this project, or for other projects, first setup the programming IDE of your choice. The information and instructions detailed here is based on using the Arduino IDE, but the ATMEL Studio, Keil, or other suites which support ARM architecture should also be usable.

If following this guide, start by following the Arduino IDE setup instructions, install the listed libraries, adjust the configuration files, and load the board with the following code. If you do not setup the configuration files first, then the board will load with the incorrect setup and fail to work correctly.

### Arduino IDE Software Setup

Spark fun has an excellent write up regarding setting up the Arduino IDE to use the SAMD21 Mini breakout located [here](https://learn.sparkfun.com/tutorials/samd21-minidev-breakout-hookup-guide/setting-up-arduino). The only issue to highlight in addition to the information in this guide is the frequency of the IDE not successfully writing to the board. 

Normally when writing to the board, it takes multiple attempts to program, however if after four or five tries an error continues to occur, there is most likely another issue. Some of the items that prevented writing to the board include any terminal actively accessing the board, having multiple sketches open at the same time, or the board not entering the programming state. If the board does not enter the programming state, indicated by the blue and yellow LED lights remaining consistently on, double tap the reset button in quick succession to manually enter the state.

If the board has already been programmed with a sketch which disables the USB function of the board, which is the case in most of the released versions of the low power code, programming mode will have to be entered manually, as the IDE can't send a successful change signal.

### Settings and Configuration Changes

In order to setup the serial connection for the bluetooth device, one of the additional Sercom parts will need to be activated as a serial port. There are a total of five sercom ports, but only Sercom2 will need to be activated for the prototype project. Activating the ports requires the variants configuration files to be edited which are located in the `arduino-1.8.2/hardware/arduino/avr/variants/modulo_samd21/` folder. This folder is setup after installing the arduino SAMD core boards in the IDE. The location of the arduino folder, and the current software version may be different, so it may take some digging to find the location of the variants folder depending on the file system. 

**If you would like to skip the rest of the steps, replace the default variant.cpp and variant.h with the files provided in the VIP_Spring2017 repository.**

To setup the port, the sercom device needs to be added in the variant.cpp file.

```
Uart Serial3(&sercom2, PIN_SERIAL3_RX, PIN_SERIAL3_TX, PAD_SERIAL3_RX, PAD_SERIAL3_TX);
```

Depending on the version of the board installation, this may already be setup in the cpp file. This code indicates that the Serial3 port uses sercom2, and then sets the pins and power pads to be used to control the port. These options are setup in the variant.h file. The following will need to be added to the file to activate pins 5 and 2 for the sercom2.

```
// Serial3
#define PIN_SERIAL3_RX       (45ul)               // Pin description number for PIO_SERCOM on D5
#define PIN_SERIAL3_TX       (44ul)               // Pin description number for PIO_SERCOM on D2
#define PAD_SERIAL3_TX       (UART_TX_PAD_2)      // SERCOM pad 2
#define PAD_SERIAL3_RX       (SERCOM_RX_PAD_3)    // SERCOM pad 3
```

This will set the RX to pin 5, and the TX to pin 2. The power pads are determined from the datasheet of the SAMD21 board. Once this setup is complete, the port can be accessed in the arduino ide by setting up the Serial3 port as any other serial port using the serial begin function. The device can be used similarly using the Serial3.xx commands.

[[doc/seniorDesignSpring17/state_diagram.jpg]]

### Program States 

***

> [SAMD21 Controller INO Code](https://github.gatech.edu/llerner3/vip/blob/VIP_Spring2017/wirelessLowPowerNode/samd21_setup_4_19_3mA_sleep/samd21_setup_4_19_3mA_sleep.ino)

> []()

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


#### Transmission State

The transmit state is entered if the system detects an active BLE connection. The code for the transmission state transition is placed at the bottom of both the main loop collection state code, as well as the GPS-off collection state loop.

If the in GPS-on collection state, the unit checks for a BLE connection, and if one is found, the unit sets the state count to 1, which will place the device into transmission state. If a connection is not found, then the device enters sleep mode after disabling the BLE device power.

```
if (ble.isConnected()) 
    {
      SerialUSB.println("BLE Connection Detected.");
      stateCount = 1;
    } else {
      digitalWrite(BLE_Power, LOW); // BLE off.
      napTime(40);
      delay(50);
      timer = millis(); // reset the timer
    }
```

In the GPS-off collection state, the unit checks for a BLE connection in similar fashion to the GPS-on state, and if detected will change the state to 1 to enter the transmission state code. The unit then exits the GPS-off loop with the break command.

```
if (ble.isConnected()) {
      SerialUSB.println("BLE Connection Detected.");
      stateCount = 1;
      SerialUSB.println(stateCount);
      break;
    } else {
      digitalWrite(BLE_Power, LOW); // BLE off.
      // Check to see if a day has passed since the GPS has been on.
      // The GPS needs to fix atleast once every 24 to stay in a 'warm' fix.
      // If not, the GPS will take multiple minutes to fix.
      if ( rtc.getDay() != dailyFix ) {
        GPSOn = true;
        //dataString = "REACTIVATING GPS FOR DAILY FIX.";
        //saveData();
      }
      // If the GPS device was deactivated after not finding a fix, the device
      // is reactivated after an hour of being powered off. 
      if ( GPSreactivate == rtc.getHours() ) {
        GPSOn = true;
        GPSreactivate = 25;
      }
      napTime(40);
      delay(50);
      timer = millis(); // reset the timer
    }
  }
```

If there is no BLE connection detected, the unit checks to see if the system is in a new day, and if it is reactivates the GPS so that it can obtain its daily fix. Finally, before going to sleep the device also checks to see if the GPSreactivate tag matches the current time, if it does, then it will power on the GPS device as well.

Once in the transmission state, the unit creates a new buffer, opens the SD card file, and then begins to transfer the data across the BLE device. After successfully transmitting the data, the unit sets the state count back to 0 to transition into the collection state, holds the BLE device on through the next sleep cycle to guarantee a complete transmission of data, then enters sleep mode.

```
else if (stateCount == 1) 
   {
    SerialUSB.println("Enetering transmit state.");
    String output = "";
    dataString = "END OF FILE.";
    saveData();
    delay(50);
    File dataFile = SD.open(FILE_NAME);
    delay(50);
    SerialUSB.println("Data File Open.");
    //delay(100);
    while ( dataFile.available() ) 
    {
      ble.print((char)dataFile.read());
    }
    
    SerialUSB.println("Closing Data File.");
    dataFile.close();
    SerialUSB.println("Deleting Current data file.");
    if ( SD.exists(FILE_NAME) )
    {
      //SD.remove(FILE_NAME);
    }
    ble.print("Data transmission completed.");
    delay(50);
    stateCount = 0;
    bleReset = true;
    napTime(40);
    delay(50);
    timer = millis(); // reset the timer
  }
```




