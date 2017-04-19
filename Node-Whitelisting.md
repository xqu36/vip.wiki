# Whitelisting

A whitelist is defined as a list of entities that will be approved within a system. It is the opposite of blacklisting in that the list items are the only items that will be accepted by a system. As far as this project goes, a whitelist can be utilized to further enhance the secure boot process of each node. 

## Enhancing Secure Boot

As one of the sensor nodes boots up, it will go through the secure boot process to make keys and to encrypt the bitstream so that the keys can be used securely. Whitelisting can further enhance the security of this process by confirming that a node has not been altered. For example, the whitelist will consist of a list of the current unique node IDs in deployment. These IDs can then be compared to the ID of a node in the boot process. If the ID of the node in the boot process does not match any of the IDs on the whitelist, then the system can indicate that a node has been tampered with and order a shutdown of node to avoid further complications.

## Current Implementation

Currently, the Bash script below performs the whitelist comparison. 

## Next Steps

The end goal is to perform the whitelist comparison within the hardware on the FPGA:    

1.) Rather than having the whitelist in a file, put it in the block RAM on the Zedboard    

2.) Design a state machine that will iterate through the list in the BRAM and compare it to the ID of the current node in hardware
