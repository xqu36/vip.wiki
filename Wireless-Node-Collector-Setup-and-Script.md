## Collection Device Setup and Scripts

### Bluetooth 4.0

The bluetooth BLE device is supported by most, if not all BT 4.0 transceivers. BLE devices have two roles, the central role can connect to multiple peripheral devices, but the peripheral device can only broadcast a signal, but will not connect. The central acts as the master device, while the peripheral acts as the slave device. The Adafruit Bluefruit is a peripheral device, and therefore the sink system must be BT 4.0 compatible, as well as can act as a central device. while the maximum theoretical speed of the BLE device is 1Mbps, the "achievable" top speed is around 10kbps. The current method of transmitting data as a UART pass through device however, is achieving significantly lower speeds.

The switch on the bluefruit device can be placed in either position, as the board programming will control the mode of the device through the MOD pin. If the MOD pin is left open, the device must be placed into the UART mode.

The power to the device is controlled through the use of a NPN BJT transistor controlling the ground connection of the unit. Power is turned off to the device whenever the unit goes into sleep mode, except for immediately following a transmission state, in which the BLE device is left on through the first sleep state to allow for a clean disconnect from the reader side script.

According to the BT 4.0 standard, the unit should have a transmit distance of approximately 50 meters. Successful tests were performed at greater than 30 meters in a clear space.

BLE PIN | SAMD21 PIN | PIN SETTINGS
--- | --- | ---
Vin | Batt V+ | 3.3V
GND | 3904 Collector | GND
RXI | 2 | Sercom2 TX
TXO | 5 | Sercom1 RX
MOD | 6 | Digital Out
CTS | GND | GND

> All pins not listed remain open.

### Node Printout Options

The data collection and transmission processes allow for two modes of formatting. The "verbose" mode parses the data out and adds easy to read titles to the data in the text document. Verbose can be used for debugging or demonstrations to allow for more user friendly readouts of the information. Because the verbose mode adds additional characters and line formatting, this format takes longer to successfully transmit data, as well as takes up additional storage space.

[[doc/seniorDesignSpring17/wirelessNodeVerboseData.png]]

Alternatively, the data can be arranged in a comma separated value format. This version of formatting allows for faster transfer speeds, greater storage amounts, and should be easier to transfer into the Tech Cities database system. 

[[doc/seniorDesignSpring17/wirelessNodeCSVData.png]]

The mode is controlled by the definition variable at the beginning of the .ino code. Set the flag to false to save in verbose mode.

```
#define CSV_FILE_FORMAT     false // Boolean operator to set CSV on/off.
```

### Python Collection Script

The collection script is a modified version of the [adafruit python wrapper](https://github.com/adafruit/Adafruit_Python_BluefruitLE). The timeout settings have been increased, as well as the collecting and printing formats of the script.

In order for the script to run successfully, there are a couple of setup requirements. The library from the github site listed above will need to be downloaded and installed using the 'sudo python setup.py install' command. Secondly, 
the blueZ package may need to be downloaded or updated to the latest version in order to run the bluetoothd daemon. The daemon must be run in the experimental mode in order for the device to be able to connect. There is a brief description of how to launch the daemon in experimental mode from by editing the rc.local inside the read me of the library github page, however this method does not always work.

If the daemon does not launch with the experimental tag after adjusting the rc.local, which can be checked by running 'ps aux | grep bluetoothd', the configuration files of the bluetooth service will need to be adjusted according to [this page information](https://learn.adafruit.com/install-bluez-on-the-raspberry-pi/installation#enable-bluetooth-low-energy-features). Edit the file '/lib/systemd/system/bluetooth.service' with the code listed below, changing the ExecStart entry of the service tag.

```
[Service]
Type=dbus
BusName=org.bluez
ExecStart=/usr/local/libexec/bluetooth/bluetoothd --experimental               
NotifyAccess=main
#WatchdogSec=10
#Restart=on-failure
CapabilityBoundingSet=CAP_NET_ADMIN CAP_NET_BIND_SERVICE
LimitNPROC=1
```

After these adjustments, the sink device should be able to successfully run the python script.

### Test Results and Expectations

Testing of the script to collect data from the wireless sensor node was successful for distances greater than 10 meters, with file sizes up to 10kb. 

Current speeds are under the estimated 10kbps capable by BLE devices.

***

> [BLE Library Setup Information](https://github.com/adafruit/Adafruit_Python_BluefruitLE)

> [Sink Side Python Script](https://github.gatech.edu/llerner3/vip/tree/VIP_Spring2017/wirelessLowPowerNode/collectorPythonScript)