# Remote Firmware Update Process
## Table of Contents
1. [Abstract](Remote-Firmware-Update-Process-%5BIn-progress%5D#abstract)
2. [Visual Diagram](Remote-Firmware-Update-Process-%5BIn-progress%5D#visual-diagram)
3. [Manufacturing](Remote-Firmware-Update-Process-%5BIn-progress%5D#manufacturing-center)
4. [Update Server](Remote-Firmware-Update-Process-%5BIn-progress%5D#update-server)
5. [Session Authentication](Remote-Firmware-Update-Process-%5BIn-progress%5D#session-authentication)
6. [Hardware Configuration](Remote-Firmware-Update-Process-%5BIn-progress%5D#hardware-configuration)

## Abstract
The purpose of this document is to outline the entire process of the remote firmware update as well as explain the security concerns and limitations of the implementation. In the context of this document, a remote firmware update will be defined as the process of an embedded device in the field downloading, verifying, and configuring a new version of firmware that is stored on an Internet accessible remote server. 

The process starts at the manufacturing center where a public and private key pair will be generated using openSSL. The key generation script can be run with
``` ./key_generation_zedboard.sh ```
on any Unix computer with openSSL installed. The script creates a .nky file in the directory from which it is run. That file can be programmed to the BBRAM in the Zedboard. The device will give the public key to the manufacturer, who will then store the public Update Server, an Internet accessible remote server. Once the embedded has been initialized with factory default firmware and placed in the field, the AOT device will query the Update Server periodically to check if there is a newer version of firmware. If there are no updates, the AOT device continues its operation, but in the case of a newer version, the AOT device will initiate an SSH connection. To establish the connection, the Update Server will generate a challenge message using the public key that was previously stored from the manufacturing process. After successful authentication, the AOT device will use rsync over SSH to download the newest firmware. The Xilinx secure boot process will ensure the authenticity and integrity of the firmware by verifying digital signature before executing any alterations the FPGA fabric. In the case of malicious or accidental interruption during the update, the device boot from a secondary slot that contains non-corrupted boot image, “Golden” image, that will attempt to restart the firmware upgrade process. Once the AOT device successfully loads the new firmware update, it will respond to the Update Server with a successful update verification message. 

The remaining portion of this document will outline the fine technical details, the team’s stated assumptions, the possible attack vectors, and the logic that led the security team to make this selection in each step of the firmware update process. Ideally, the openness of this policy will allow for any individual to scrutinize the policy, which will result in the team to refine and develop the "best" solution for the Array of Things project. 

## Visual Diagram
[[images/security_images/remote_firmware_upgrade/Remote_Firmware_Update.png]]

## Manufacturing Center
##### Key Generation
Xilinx's encryption features describe specifically what types of keys are to be generated and in what format they should be stored. In brief, a generated key useful for secure boot consists of an AES key to decrypt the bistream and an HMAC key to authenticate the decrypted bitstream stored in a ".nky" file.
#### Assumptions
#### Attack Vectors
#### Reasoning

## Update Server
The update server will store the public keys generated from the boards during the manufacturing process. To handle the key management, an LDAP system would be implemented on the server to verify the authenticity of the board before sending data to the board. These keys will be used to authenticate the client as well as establish an SSH tunnel. With the ssh tunnel established, the client will download the new image using rsync over SSH.  
#### Assumptions
* It is always assumed that the Update Server will be compromised

#### Attack Vectors
* With the public facing website, the server could be easily compromised with common attack strategies such as injection flaws, cross-site scripting, etc.
* DOS/DDOS could take down the server.

#### Reasoning
* This approach ensures that the entire communication session is secure and prevent attacks from eavesdropping as well as man in the middle attacks. It ensures data integrity and confidentiality while maintaining accessibility of the firmware update.   

#### Issues
* Key management and ensuring that no one is able to forge and put public keys onto the server.

## Session Authentication
To establish a new connection, the client will contact the Update server and go through the typical SSH session initiation process of exchanging their public keys and encrypting a test message to ensure the authenticity of the client.

#### Assumptions
* The SSH session protects against sniffing and well as man in the middle attacks

#### Attack Vectors
* Denial of service the board to prevent authentication

#### Reasoning
* SSH is an established protocol for initiating standard communication.

## Hardware Configuration
##### BBRAM
Keys will primarily be stored in the onboard Battery-Backup RAM. This secure key-storage location was chosen over the eFUSE array because power to the BBRAM can be shorted in the event of tampering, clearing the stored key and effectively locking down the sensor node.
##### Anti-tamper
#### Assumptions
#### Attack Vectors
#### Reasoning

