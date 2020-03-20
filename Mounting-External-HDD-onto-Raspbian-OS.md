These are step-by-step instructions for the automatic mounting of an external HDD onto Raspbian OS.

## Prerequisites
Find the format of the HDD. If the HDD is formatted using exfat, you need to install additional package otherwise it should be supported. If using unsupported format, search for how to get it online.
```bash
$ sudo apt-get update
$ sudo apt-get install exfat-fuse
```

## Mount Manually
1. Plug the HDD into the raspberry pi or an external USB hub if there.
2. Search if the HDD is connected by using 
```bash
$ sudo lskld
```
You should be able to see the name of the HDD within that list.

3. Run the following command to get the location of the disk partition.
```bash
$ sudo blkid
```
For example, your result is `/dev/sda1`

4. Create a target folder to be the mount point of the HDD. The mount point name used in this case is `PIHDD`. You can specify a name of your choice. Run the following command
```bash
$ sudo mkdir /mnt/PIHDD
```
5. Finally manually mount the HDD to the folder
```bash
$ sudo mount /dev/sda1 /mnt/PIHDD
```

## Mount Automatically
1. Create a target folder to be the mount point of the HDD. The mount point name used in this case is `PIHDD`. You can specify a name of your choice. Run the following command
```bash
$ sudo mkdir /mnt/PIHDD
```
2. Get the UUID of the disk partition. Run the following command:
```bash
$ sudo blkid
```
3. Find the disk partition from the list and note the UUID. For example, `5C24-1453`.
4. Edit the fstab file using a command line editor such as nano. Run the following command:
```bash
$ sudo nano /etc/fstab
```
5. Add the following line in the fstab file.
```
UUID=5C24-1453 /mnt/PIHDD exfat defaults,auto,umask=000,users,rw 0 0
```
**NOTE: In automatic mount, the HDD must be connected to the RPI on start-up else the RPI will not recognize it**