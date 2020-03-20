# Whitelisting

A whitelist is defined as a list of entities that will be approved within a system. It is the opposite of blacklisting in that the list items are the only items that will be accepted by a system. As far as this project goes, a whitelist can be utilized to further enhance the secure boot process of each node. 


## Enhancing Secure Boot

As one of the sensor nodes boots up, it will go through the secure boot process to make keys and to encrypt the bitstream so that the keys can be used securely. Whitelisting can further enhance the security of this process by confirming that someone has not altered a node. For example, the whitelist will consist of a list of the current unique node IDs in deployment. These IDs can then be compared to the ID of a node in the boot process. If the ID of the node in the boot process does not match any of the IDs on the whitelist, then the system can indicate that a node has been tampered with and order a shutdown of the node to avoid further complications.

## Current Implementation (Update 11/26/17)
Currently, this Bash script is in the board's build in the Fall 2017 branch, and successfully compares the values in the whitelist to the booting node's Device DNA, automatically shutting down the box is there is not a match. Currently, this script is not a standalone script, but a method included in the [setidentity.sh](https://github.gatech.edu/llerner3/vip/blob/VIP_Fall2017/fpga/sw/apps/setup/setidentity.sh) script located in /etc/init.d when it is actually placed in the file system of the Zedboard (located on the SD card). In order to run the whitelist method, setidentity.sh was modified to call the method below at line 42, and the variable "$DEVICE_DNA_FOR_WHITELIST" was created to store the Device DNA for the check. The last thing to be done with this script is to make it be able to notify other hardware of the result, but this will most likely be done in the hardware implementation and not the software one.

Note: This code follows a flowchart and references phases of the flow chart. It is shown below the code

	START=1107296256
	END=1107300351
	STATE_FLAG=0 #  0=pending, 1=OK, 2=fail

	whitelist_checker () {
		HEX_INDEX1=0
		HEX_WORD1=""
		HEX_INDEX2=0
		HEX_WORD2=""
		WHITELIST_ENTRY=""
		echo "$DEVICE_DNA_FOR_WHITELIST" > $OUTPUT_FILE2

		for ((i=$START; i<=$END; i=${i}+8))
		do
			#Part A on flowchart
			HEX_INDEX1=$i
			HEX_INDEX2=$(($i+4))
			printf -v HEX_INDEX1 '%x' "$HEX_INDEX1"
			printf -v HEX_INDEX2 '%x' "$HEX_INDEX2"
			#echo "$HEX_INDEX1 $HEX_INDEX2"

			#Part B on flowchart
			HEX_WORD1="$(/etc/init.d/peek 0x${HEX_INDEX1})"
			HEX_WORD2="$(/etc/init.d/peek 0x${HEX_INDEX2})"
			#echo "$HEX_WORD1 $HEX_WORD2"

			#Part "Cond" on whitelist
			if [[ "$HEX_WORD1" == "0x00000000" && "$HEX_WORD2" == "0x00000000" ]]; then
				echo "no more whitelist positions! Powering down"
				STATE_FLAG=2
                                poweroff
				break
			fi

			#Part C on flowchart
			HEX_WORD1=${HEX_WORD1:2:10}
			HEX_WORD2=${HEX_WORD2:2:10}
			#echo "$HEX_WORD1 $HEX_WORD2"

			#Part D on flowchart
			HEX_WORD1="$(echo ${HEX_WORD1:6:2}${HEX_WORD1:4:2}${HEX_WORD1:2:2}${HEX_WORD1:0:2})"
			HEX_WORD2="$(echo ${HEX_WORD2:6:2}${HEX_WORD2:4:2}${HEX_WORD2:2:2}${HEX_WORD2:0:2})"
			#echo "$HEX_WORD1 $HEX_WORD2"

			#Part E on flowchart
			WHITELIST_ENTRY="$HEX_WORD1$HEX_WORD2"
			echo "$WHITELIST_ENTRY"

			#Part F on flowchart (WHITELIST_ENTRY == DEVICE_DNA_FOR_WHITELIST)
			if [ "$WHITELIST_ENTRY" == "$DEVICE_DNA_FOR_WHITELIST" ]; then
				echo "Device DNA match!"
				STATE_FLAG=1 #Part G on flowchart
				break
			else
				echo "No match, onto the next entry"
			fi

			#NOTE: Part H&I on the flowchart are done by the for loop itself
			#(See the second/third statement of the loop)
			done

		if [ STATE_FLAG == 0 ]; then
			STATE_FLAG = 2
                        poweroff
		fi

		echo "finished with state flag $STATE_FLAG"
	}

![](images/security_images/whitelist/WhitelistFlowchart.jpg)

## Next Steps

The end goal is to perform the whitelist comparison within the hardware on the FPGA. Since the actual whitelist is already within the FPGA fabric on the block RAM, there is only one step left:       

1.) Design a state machine that will iterate through the whitelist in the BRAM and compare it to the ID of the current node in hardware
