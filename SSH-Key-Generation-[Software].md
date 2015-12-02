# SSH Key Generation [Software]
## Table of Contents
1. [Purpose](Remote-Firmware-Update-Process-%5BIn-progress%5D#abstract)
2. [Visual Diagram](Remote-Firmware-Update-Process-%5BIn-progress%5D#visual-diagram)
3. [Manufacturing](Remote-Firmware-Update-Process-%5BIn-progress%5D#manufacturing-center)

## Purpose
The purpose of this page is to demonstrate how to generate an asymmetric key (RSA) using Linux. This method of key generation will be used for the initial deployments of the Array of Things device in the field; however, there are plans to shift this mechanism into the FPGA fabric. Regardless, the underlying principal of using asymmetric keys to initialize communication is still relevant. Additionally, you can generate your own keys to supplant traditional password login mechanism on remote servers--no more typing!

## Prerequisites
Most *nix versions have ssh bundled with the OS; however, there are a few version that may not include it. First check that your machine has ssh by running the following command:
``` ssh -h ```
to pull up the basic help window. Also, the default Ubuntu core running on the Zedboard/Zybo should have ssh naively. If not, you can see this page (soon to come) of how to install new packages. 

## Generating Public/Private Key Pairs
The first step in establishing the passwordless session is to generate the key pair. To do this, execute the following commands:

``` mkdir ~/.ssh ```

``` chmod 700 ~/.ssh ```

This will generate the local storage location for the keys as well as set the correct permissions on the file. Next, generate the 4096 bit RSA key with the following command:

```ssh-keygen -t rsa -b 4096``` 

By default, it will add the key to the default location in the ~/.ssh folder. After generating the key, login to the machine t