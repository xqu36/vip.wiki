# V1.1 - Update

The V1.1 build is based on the v1.0 build with the following changes, updates, and improvements. Anything not covered on this page, or for starting a new node build-out, refer to the [v1.0 page](https://github.gatech.edu/llerner3/vip/wiki/!---v1.0-Deployment).

_Deployed X/XX/2016, at North Avenue and Spring St._

>[v1.1](/llerner3/vip/releases/tag/v1.1)

#### Related V1.1 Pages

>[BRAM Initialization](https://github.gatech.edu/llerner3/vip/wiki/%5Bv1.1%5D-BRAM-Initialization)

>[Software Updates](https://github.gatech.edu/llerner3/vip/wiki/%5Bv1.1%5D-Software-Updates)

>[Firmware Updates](https://github.gatech.edu/llerner3/vip/wiki/%5Bv1.1%5D-Firmware-Updates)

>[v1.1 Arduino Scripts](https://github.gatech.edu/llerner3/vip/tree/master/enclosure/arduinoScripts)

>[DNA Device Reader](https://github.gatech.edu/llerner3/vip/wiki/%5Bv1.1%5D-DNA-Device-Reader)

#### v1.1 Change Log

**BRAM initialization.**
* See [BRAM initialization.](https://github.gatech.edu/llerner3/vip/wiki/%5Bv1.1%5D-BRAM-Initialization)

**Software and Firmware update process.**
* See [software updates.](https://github.gatech.edu/llerner3/vip/wiki/%5Bv1.1%5D-Software-Updates)
* See [firmware updates.](https://github.gatech.edu/llerner3/vip/wiki/%5Bv1.1%5D-Firmware-Updates)

**DNA Device Reader functionality.**
* See [DNA Device Reader](https://github.gatech.edu/llerner3/vip/wiki/%5Bv1.1%5D-DNA-Device-Reader)

**Significant changes made to the build script and rootfs.**
* Cron jobs were moved from crontab to /etc/cron.d. In cron.d, files are created which contain the cron jobs, which then execute the sentinel_script, and sentinel2 scripts. This allows for the cron job setup to be automated in the build script. The cron.d format differs slightly from the crontab -e format, by adding the user to run the job as in the cron job line. For example, the `healthMon` cron job should be formatted to run the `sentinel2.sh` script as the `ubuntu` user. 


```
* * * * * ubuntu cd /home/ubuntu/ev; /bin/bash /home/ubuntu/cronScripts/sentinel2.sh
```

* In order to allow the health monitoring and sentinel scripts to run as the `ubuntu` user and not as `root`, the `poweroff` and `reboot` commands must be allowed to run without requiring the root password. While this was completed for the v1.0 deployment, the process of adding the commands into the `/etc/sudoers.d/` directory has now been automated in the `build_chroot.sh` script.

```
echo "ubuntu localhost = (root) NOPASSWD: /sbin/reboot" >> /etc/sudoers.d/reboot
echo "ubuntu localhost = (root) NOPASSWD: /sbin/poweroff" >> /etc/sudoers.d/poweroff
```

* Ubuntu is now added to additional user groups to allow for `threadedpoll.py` and other python scripts to be run without sudo access. The groups added are i2c, audio, video, and dialout. Because the i2c group is only created through the addition of the i2c packages, the commands for adding the user to i2c groups must be executed after the package installation sub section of the `build_chroot.sh` script.

* The build script now sets the `poweroff` command in the health monitoring script to commented by default. This setup will allow for development on the zedBoard without being connected to the Arduino circuit. In order to test the Arduino systems, or to prepare the node for deployment the `sudo poweroff` command will need to be enabled in the `/home/ubuntu/cronScripts/sentinel2.sh` script.

**Arduino health monitoring changes.**
* A bug fix to the health check function was implemented to prevent unwanted restarting. The script now reads the return signal 'missionAbort' inside the countdown sequence if statement to detect changes of the signal. The new code will detect any change, and not just a high signal response, on the return signal line.

```
for(countDown = 0; countDown < 120; countDown ++) {
      delay(1000);
      missionAbort = digitalRead(deadManRx);
      // If statement activated if health of board is ok and no reset needed.
      if(missionAbort != signalMatch) {
        digitalWrite(deadManTx, LOW);
        break;
      } else {
        Serial.write("Houston, we have a problem.");
        Serial.println();
      }
      // If statement for an unresponsive board, recycles power and waits one second.
      if(countDown == 119 ) {
        digitalWrite(relayControl, LOW);
        digitalWrite(deadManTx, LOW);
        delay(1000);
        break;
      }
```
* Added the `deadMan_dev` arduino scripts. The scripts run the health monitoring function every 5 minutes, and the force shutdown function every 12 minutes to allow for rapid testing and debugging.

**Power circuit additions.**
* To power the +1.2v battery for the BBRAM, two sets of two female jumpers were added to the additional space of the PCB2 power board. Along with the jumpers, a .01 uF decoupling capacitor was soldered along side the jumpers to prevent voltage drops to the BBRAM. Male jumper pins are soldered onto the zedboard battery connectors as well to allow the completion of the battery circuit.

**Added System Identifier.**
* /etc/uniqsysidentity.conf was created to more easily differentiate between incoming data from different nodes.  All scripts have now been modified to place the first line of the file into a standardized JSON tag called "Identity." For consistency, all future packets need to follow this procedure as it allows for easy identification of incoming traffic from a diverse range of nodes. 