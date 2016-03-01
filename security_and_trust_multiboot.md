# Multiboot Outline

##Synopsis
The purpose of this document is to fully flesh out all the subtle technical details and requirements of the Multiboot process. For clarification, this document defines Multiboot as the process of establishing a secure boot mechanism (Git Issue #5), the capabilities of falling back to a functional "Golden" image in the case of an error (Git Issue #14), and the ability of the initial First Stage Boot Loader (iFSBL) to load newer versions of firmware from the SD card to the board's QSPI flash memory (Git Issues #9, #11). Additionally, this document contains an outline of S&T's current list of questions, misunderstandings, and problems regarding the Multiboot process. 

It is imperative that the Multiboot process be completed before the first release of the functional product. Without this process in place, field units are susceptible to malicious attackers installing unauthenticated custom builds as well as creating a foothold for potential DOS scenarios--all of which subverts the integrity and accessibility of the field units.

##Flow Chart of Overall Sequence

###Relation to Xilinx Documentation
![alt text](images/security_images/muiltiboot/bootROM_code_flow.png "Xilinx BootROM Code Flow Diagram")

![alt text](images/security_images/muiltiboot/flash_partitions.png "Xilinx Flash Partition Diagram")

![alt text](images/security_images/muiltiboot/hardware_flow_diagram.png "Xilinx Hardware Multiboot Flow Diagram")


*Prettier graphic to come*

##Secure Boot Process

##FSBL FallBack vs. FSBL Multiboot

###Definitions
Although seemingly synonymous, FallBack and Multiboot provide distinct functions. To avoid confusion, Xilinx defines these functions as follows (UG821 pg 34 & 44):

FSBL Fallback Feature is a recovery mechanism that occurs within the FSBL. Upon encountering an error condition, the FSBL enables the BootROM to load another bootable image present in flash memory. For our purposes, a bootable image is one that contains a valid authentication certificate. To create this functionality, the FSBL updates a multiboot register and initiates a soft reset. This actions results in the BootROM executing and loading the next present, valid image. 

FSBL Multiboot is the mechanism that allows the currently executing FSBL to load and run another FSBL located at a different section of memory. To load the next image, the currently executing image explicitly sets the Multiboot register to the address of the next FSBL. Once set, the system conducts a soft resets which results in the BootROM to jump to the new specified address and start the next FSBL. This process should only occur if the image stored at the address in the Multiboot register has been authenticated

###Pitfalls & Comparative Analysis


###Comparative Analysis

###

###Current Problems

##Loading New Version of Firmware
Ideally, the iFSBL should actually handle the update process by doing the following:
1. Check image at known update location on SD card
2. If an update image is present, it will be encrypted and authenticated so the FSBL must read the partition header to ensure the update came from us
3. BootGen allows for the insertion of a user-defined field in authentication certificates so this field will be read in along with the HMAC and signature.
4. If the version number from the user-defined authentication certificate field on the SD card is greater than the version number from the user-defined authentication certificate field stored in QSPI, the iFSBL loads the update image into OCM and then writes it to QSPI, overwriting the previous update image with a lower version number.
###Backup U-boot Solution

###Current Problems
