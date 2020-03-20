# Multiboot Outline
## Table of Contents
1. [Synopsis](security_and_trust_multiboot#synopsis)
2. [Flow Chart](security_and_trust_multiboot#flow-chart-of-overall-sequence)
3. [Secure Boot Process](security_and_trust_multiboot#secure-boot-process)
4. [FSBL FallBack vs. FSBL Multiboot](security_and_trust_multiboot#fsbl-fallback-vs-fsbl-multiboot)
5. [Loading New Version of Firmware](security_and_trust_multiboot#loading-new-version-of-firmware)
6. [Potential Security Concerns](security_and_trust_multiboot#potential-security-concerns)

## Synopsis
The purpose of this document is to fully flesh out all the subtle technical details and requirements of the Multiboot process. For clarification, this document defines Multiboot as the process of establishing a secure boot mechanism (Git Issue #5), the capabilities of falling back to a functional "Golden" image in the case of an error (Git Issue #14), and the ability of the initial First Stage Boot Loader (iFSBL) to load newer versions of firmware from the SD card to the board's QSPI flash memory (Git Issues #9, #11). Additionally, this document contains an outline of S&T's current list of questions, misunderstandings, and problems regarding the Multiboot process. 

It is imperative that the Multiboot process be completed before the first release of the functional product. Without this process in place, field units are susceptible to malicious attackers installing unauthenticated custom builds as well as creating a foothold for potential DOS scenarios--all of which subverts the integrity and accessibility of the field units.

## Flow Chart of Overall Sequence

### Relation to Xilinx Documentation
![alt text](images/security_images/muiltiboot/bootROM_code_flow.png "Xilinx BootROM Code Flow Diagram")

## Secure Boot Process

![our_secure_boot](https://github.gatech.edu/github-enterprise-assets/0000/5024/0000/0997/2e244900-e14b-11e5-81de-02ccce0ba7c8.png)

## FSBL FallBack vs FSBL Multiboot

### Definitions
Although seemingly synonymous, FallBack and Multiboot provide distinct functions. To avoid confusion, Xilinx defines these functions as follows (UG821 pg 34 & 44):

FSBL Fallback Feature is a recovery mechanism that occurs within the FSBL. Upon encountering an error condition, the FSBL enables the BootROM to load another bootable image present in flash memory.  To create this functionality, the FSBL updates a multiboot register and initiates a soft reset. These actions result in the BootROM executing and loading the next present, valid image. 

NOTE: For our purposes, a bootable image is one that contains a valid authentication certificate.

FSBL Multiboot is the mechanism that allows the currently executing FSBL to load and run another FSBL located at a different section of memory. To load the next image, the currently executing image explicitly sets the Multiboot register to the address of the next FSBL. Once set, the system conducts a soft resets which results in the BootROM to jump to the new specified address and start the next FSBL. 

NOTE:This process should only occur if the image stored at the address in the Multiboot register has been authenticated

### Comparative Analysis
These distinctive mechanisms can either be used individually or in tandem. From a security perspective, using only the FSBL multiboot functionality would be ideal because it only allows images at pre-specified locations to be loaded from the QSPI flash memory; however, more testing is necessary to determine which capabilities should be enabled.

### Memory Layout
In order for our project to take advantage of these mechanisms, the memory in QSPI flash needs to be structured as illustrated below:

[[images/security_images/muiltiboot/flash_partitions.png]]

The diagram shows three distinct bootable images laid out in QSPI flash memory. At address 0x0, the initial FSBL is the first image the BootROM code initializes and executes. Once running in our design, the initial FSBL performs the necessary setup--more discussed in the next section--and loads the address of the next image into memory--in this case 0x400000. This next image is the update image: the main image of the project created by the VIP team. Ideally, this will the main image running on the device; however, in the event of a failure to load, the device loads the third image, the "Golden" image. The "Golden" image is a light weight backup system that will only contain code necessary to reach out to the remote update firmware server to attempt to download a new version of the update image as well as communicate to the server that an error had occurred. Once completed, the "Golden" image will reboot the device which will result in the boot process to restart.      
   
### Current Problems

## Loading New Version of Firmware
The firmware update mechanism is created using a combination of functionality within the initial FSBL. In software, the FSBL will orchestrate the process of moving a newly downloaded version of firmware located on the SD card to the bootable QSPI flash memory as well as initializing and loading the new image. In the event of a failure, the FSBL will load the "Golden" image which will attempt to download a new version of firmware on the system. Ideally, the iFSBL should actually handle the update process by doing the following:

1. Check image at known update location on SD card
2. If an update image is present, it will be encrypted and authenticated so the FSBL must read the partition header to ensure the update came from us
3. BootGen allows for the insertion of a user-defined field in authentication certificates so this field will be read in along with the HMAC and signature.
4. If the version number from the user-defined authentication certificate field on the SD card is greater than the version number from the user-defined authentication certificate field stored in QSPI, the iFSBL loads the update image into OCM and then writes it to QSPI, overwriting the previous update image with a lower version number.

### FSBL Code Modifications
To provide the desired firmware update capabilities, the FSBL needs to be modified as demonstrated below:

    int main() {
    ...
    // The board detects the set boot mode
    if(QSPIFlashBoot() {
        // Before accessing the memory structures the devices need to be initialized\
        initQSPIFlash()
        // SD card initializing, so it can be used later to check for new version of code
        initSD()
    }
    ...
    FsblHookBeforeHandoff()
    ...
    }
    
    // Function that executes user defined logic after initializing the FPGA logic 
    u32 FsblHookBeforeHandoff() {
        ...
        // Set the multiboot_enable register
        ctrl_reg = 1 << 24
        ...
        // Test to see if there is a newer version firmware located on the SD card
        // This is done by analyzing the user defined header parameters
        if( isNewUpdate() ) {
            // Store address in memory
            u32 array[x]
            // Move new image from SD to QSPI flash
            SDAccess(&array, Partition_Addr, x)
            QSPIWrite(&array, specified_update_addr, x)
        }
        ...
    }

Inside the main function, the only modification that needs to be made is to initialize the SD card regardless of the selected boot mode; however, this initialization could be placed inside of FsblHookAfterBitstreamDload or FsblHookBeforeHandoff--two functions in which Xilinx advises customers to place their user defined logic. The difference between the two functions is that, as the name suggests, FsblHookAfterBitstreamDload executes after the bitstream is loaded into the FPGA fabric and FsblHookBeforeHandoff executes before the FSBL hands over control to the application. Next, the FsblHookBeforeHandoff routine is called and three events occur: the Multiboot control register is set to enable Multiboot functionality, the system checks using a custom function to see if a newer version of firmware is available on the SD card, and the new firmware image is loaded into QSPI depending on the version header field embedded into the new update image. 

Despite our best effort to avoid non-native functions, the design requires the addition of a few custom functions: isNewUpdate, QSPIWrite, and a slightly modified SDAccess. The isNewUpdate will require the least amount of effort as the function will simply need to read and analyze the header from an image located at a specified address on the SD card. Unfortunately, this function relies upon the modified SDAccess function. In it's default state, the SDAccess function moves data from the SD to the on-chip-memory. Ideally, the function would read the data and place it into a buffer that could then be analyzed. Lastly, the QSPIWrite functionality does not exist. The course of action at the moment is to attempt to port the Petalinux QSPI driver into the FSBL; however, the team is currently looking into available board support package (BSP) libraries that may contain the necessary functionality.     
    
### Backup U-boot Solution
In the event that modifications to the custom boot loader exceeds the stated 1.0 release cycle, it is possible to automate U-boot to download remote firmware updates as well as read/write data to and from both the QSPI flash memory and the SD card. This is not an ideal design choice because it removes the triage/update capabilities away from our Root of Trust (ROT), the initial FSBL. It is possible to extend trust from the initial FSBL to the secondary boot loader, U-boot; however, this may require alterations to the Petalinux build script to incorporate authentication by "appending" a digital signature.

That being said, on March 3, 2016 we decided to move forward with the U-Boot solution in the hope that it leads to a rapid 1.0 implementation. Although Xilinx's PetaLinux distribution bundles U-Boot into the build process, we have decided that we will build U-Boot direct from source ourselves to maintain control of the boot images on the board. The version of U-Boot used is xilinx-v2015.4 and can be found on [Xilinx's GitHub](https://github.com/Xilinx/u-boot-xlnx/releases/tag/xilinx-v2015.4). This directory was cloned into the fpga/sw/ directory of the VIP repo so that our customization of U-Boot can be version-controlled. If you are okay with a fresh copy of the entire repository and want a quick test build, run

```
source /opt/Xilinx/SDK/2015.4/settings64.sh
git clone https://github.gatech.edu/jnifong3/vip.git && cd vip/
git checkout multiboot
cd fpga/sw/u-boot-xlnx-xilinx-v2015.4
export CROSS_COMPILE=arm-xilinx-linux-gnueabi-
make zynq_zed_config
make
```

and verify that u-boot is properly built for the ZedBoard. There should be a number of generated u-boot files in the top u-boot source directory. Customization can now begin.

### Current Problems

## Potential Security Concerns
This is an unordered list of security musings that should be further investigated to evaluate if these concerns are potential valid attack vectors against the VIP project:
  
1. FSBL feature bloat. With the potential inclusion of extended functionality, the FSBL will contain additional functionalities unbeknownst to S&T that could be used by a malicious insider to gain access to the vital internals of the system. Outside of internal attacks it seems unfeasible to readily exploit the initial FSBL externally. May be possible with physical access, but our threat model determined that our anti-tamper mechanism would clear the BBRAM, thus preventing decryption of the initial FSBL.  
2. Remote firmware download separated from Root-of-Trust (ROT), the initial FSBL. If the OS or "Golden" image is explicitly assigned the task of downloading new firmware versions, the ROT is not capable of returning the system to a pre-infected state. Even if the golden image is executed at all startups, a malicious attacker may be able to corrupt the golden image and compound the attack with the fallback feature. The corruption of the "Golden" image would result in the FSBL finding the next available image, the infected update image. Now, the attacker has a persistent system to operate within.   
3. Arbitrary execution of valid images located in QSPI flash. The image header dictate whether they need to be decrypted and authenticated. Potentially a malicious attacker could insert their own image within QSPI flash that turns off authentication and decryption; however, burning the E-FUSE Array may set a value within the system that forces authentication--still needs to be tested.
4. Image Size limitation. A malicious attacker could attempt to affect availability of the system by overwriting key sections of memory. In the interest of ease of implementation. It may be best of restrict the size of new images to a set limit.
5. Read/Write Access of the QSPI from OS. A worse case scenario would be an attacker gaining access root privileges on the running OS. As root, the attacker may attempt to alter the QSPI flash memory and has the necessary privileges to access drivers that can alter QSPI flash. To prevent modification, it may be best to force the bitstreams in the update image and the "Golden" image to drive the write enable lines of the QSPI flash memory to low. This would ensure that QSPI flash couldn't be modified by the OS, and the attacker would only be capable of reading out an encrypted image.
6. Restrict initial FBSL from booting from another other than QSPI regardless of jumpers? Not sure if it will make a difference, but the removal of unnecessary functionality can help reduce the possible attack vectors. 
7. Prevent reconfiguration across ICAP? Not sure if possible or if necessary. Under the assumption that removing unused functionality is in our best interest.
8. Necessity of initial FSBL paired with bitstream to both perform validation checks? The addition of the bitstream seems to unnecessary if we can assume that the initial FSBL cannot be tampered; however, it could provide a validation mechanism to ensure the FSBL is functioning properly.