# Whitelisting

A whitelist is defined as a list of entities that will be approved within a system. It is the opposite of blacklisting in that the list items are the only items that will be accepted by a system. As far as this project goes, a whitelist can be utilized to further enhance the secure boot process of each node. 


## Enhancing Secure Boot

As one of the sensor nodes boots up, it will go through the secure boot process to make keys and to encrypt the bitstream so that the keys can be used securely. Whitelisting can further enhance the security of this process by confirming that someone has not altered a node. For example, the whitelist will consist of a list of the current unique node IDs in deployment. These IDs can then be compared to the ID of a node in the boot process. If the ID of the node in the boot process does not match any of the IDs on the whitelist, then the system can indicate that a node has been tampered with and order a shutdown of the node to avoid further complications.

## Current Implementation

Currently, the Bash script below performs the whitelist comparison.
However, it still has a few issues: it does not correctly get the whitelist IDs from CURRENT_NODE_IDS, so the whitelist IDs cannot be compared to the booting node's ID. 

     #!/bin/bash
     set -x
     
     #whitelist address start/end
     START=1107296256 
     END=1107300351  
     HEX_INDEX=
     HEX_WORD=""
     HEX_CHARACTER=""
     
     for ((i=$START; i<=${END}; i=${i}+4))
     do
       #Converts from binary to hex
       printf -v HEX_INDEX '%x\n' "$i" 
       HEX_WORD="$(/etc/init.d/peek 0x${HEX_INDEX})"
       for j in {2..8..2}
       do
  	     #Swithches the hexadecimal word from little endian into big endian
         HEX_CHARACTER=${HEX_WORD:((10 - $j)):2} 
       done
       #writes the unique IDs from the whitelist to CURRENT_NODE_ID
       echo "${i}: ${HEX_WORD}" >> CURRENT_NODE_ID
     done

     FLAG=0
     BOOTING_NODE_ID=$(cat /etc/uniqsysidentity.conf)
     BOOTING_NODE_ID=
     WHITELIST_LINES=$(cat $CURRENT_NODE_ID)

     for line in $WHITELIST_LINES             
     do
	  WHITELIST_ID=$line
          
	  if[ ${WHITELIST_ID:13} -eq $BOOTING_NODE_ID ]; then
		FLAG=1
	  fi
     done

     if [ $FLAG -eq 1 ]; then
	  echo "Node DeviceDNA is a match! Script finished executing."
     else 
	  echo "Node DeviceDNA is NOT a match! Terminating boot process..."
	  shutdown now
     fi

## Next Steps

The end goal is to perform the whitelist comparison within the hardware on the FPGA. Since the actual whitelist is already within the FPGA fabric on the block RAM, there is only one step left:       

1.) Design a state machine that will iterate through the whitelist in the BRAM and compare it to the ID of the current node in hardware
