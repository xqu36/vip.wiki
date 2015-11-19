Shell scripts to speed up various tasks. 

To edit file to change file parameters.

    sudo gedit <filename>

# Chroot

    #!/bin/bash
    #chroot into your arm device
    #change first line as per your machine
    
    sudo cd /media/<add your username>/rootfs
    sudo cp /usr/bin/qemu-arm-static usr/bin/
    sudo mv etc/resolv.conf etc/resolv.conf.saved
    sudo cp /etc/resolv.conf etc/resolv.conf
    for m in `echo 'sys dev proc'`; do sudo mount /$m ./$m -o bind; done
    sudo LC_ALL=C chroot . /bin/bash

Type exit when done