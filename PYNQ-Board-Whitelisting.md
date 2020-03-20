A whitelist is defined as a list of entities that will be approved within a system. It is the opposite of blacklisting in that the list items are the only items that will be accepted by a system. A whitelist can be utilized to further enhance the secure boot process of each node.
This whitelist operates by checking the Device DNA of the FPGA against a list of approved Device DNAs. If the Device DNA is in the list of approved values, then the boot process continues. Otherwise, the boot process is halted.

## What does the whitelist do? ##
The whitelist's main functions are to protect IP (intelliectual property) and to avoid data tampering. It ensures the software can only be run on trusted hardware, which means that if someone outside this project were able to obtain the code, they would not be able run the software on their own PYNQ board. This is beneficial because if an external party were able to run the software, it would be possible to send fraudulent information back to the server under the guise of being one of our PYNQ boards.

## What the whitelist doesn't protect against ##
If someone were to steal one of our PYNQ boards (from a sensor node or otherwise), the whitelist would still pass since the hardware still matches the whitelist. Physically stealing a board would probably have to be defeated by a physical anti-tamper circuit. Also, since the whitelist is located in the hardware of the FPGA, there would not be any way of removing that board from the whitelist, if it was found to be stolen and used maliciously.

## Components of the Whitelist ##

### Introduction ###
The whitelist is a hardware component located entirely within the fabric of the FPGA, excluding the result checking script which is located on the SD card. The VHDL of the whitelist IP is located [here](https://github.gatech.edu/llerner3/vip/blob/master/brewery/project_fsmNoIP.srcs/sources_1/new/StateMachine.vhd).

### Inputs and Outputs ###
![](images/security_images/whitelist/PYNQWhitelist/ipConnection.png)

#### Inputs ####
__clock__: Connected to the clock of the processing system (100 MHz)

#### Outputs ####
The outputs are all used to write to the memory-mapped Block RAM. They are as follows:

__clockout__: A clock signal passed through the IP with the same value as __clock__. This port is used to give the Block RAM a rising-edge signal to write the necessary values (the Device DNA and result).

__addrRam[31:0]__: A 32-bit signal that designates which memory address of the Block RAM to write to. 0xF000 has the whitelist result, 0xF004 and 0xF008 contain the device DNA of the FPGA (Two memory addresses are used since the Device DNA is 57 bits, too long to fit in one 32-bit address).

__dataInRAM[31:0]__: A 32-bit signal which is the value to write to __addrRam__. When the whitelist check is successful (the Device DNA is found), this value is 0x88888888. When it is not successful, this value is 0x0. This value is also changed to the 2 words of the Device DNA after the whitelist result has been written, in order to write the Device DNA to memory-mapped space.

__enableRAM__ and __writeEnableRAM[3:0]__: These two values enable the RAM port and allow the RAM to be written to, respectively. These values are set to high (1 for __enableRAM__ and F for __writeEnableRAM[3:0]__) at the beginning of the IP Module and are kept constant.

### State Machine ###
The State Machine is the main logic in the IP. It waits until the Device DNA has been obtained from the DNA_PORT, and then checks it against values read from the internal whitelist BRAM. It checks values until it runs out of entries or it finds a match at which point it writes the appropriate result to the memory-mapped BRAM.
![](images/security_images/whitelist/PYNQWhitelist/StateMachineFinal.png)

### Internal BRAM ###
In the whitelist system there are two different BRAMs: the memory-mapped BRAM where the processing system can read the 
whitelist result from, and a non memory-mapped BRAM which is hard coded into the whitelist IP during bitstream generation. Currently, the Internal BRAM is loaded by a .mem file named "whitelist.mem", which is a file that can contain 15 DNA_PORT values in binary. [Here](https://github.gatech.edu/llerner3/vip/blob/master/brewery/project_fsmNoIP.srcs/sources_1/new/whitelist.mem) is an example of a "whitelist.mem" file that is currently being used in bitstream generation.
There is also a wiki on adding new values to the whitelist [here](https://github.gatech.edu/llerner3/vip/wiki/Adding-Values-to-Whitelist). It is important to note that most of the signals created for the BRAM in the .vhd file are not used, since that code is meant for the BRAM to be its own separate IP block that uses those signals for inputs and outputs. The code directly writes to the BRAM instead of going through those signals, and the code that uses those signals has also been removed from the .vhd file. For an example of how the BRAM is being used, look at the BRAM_Req state in the .vhd file.

### DNA_PORT Primitive ###
A primitive in Vivado is a few lines of code that allow you to connect to some hardware component that is already present in the board and use its data. One example of this is the DNA_PORT primitive, which allows you to read out the Device DNA one bit at a time over 57 clock cycles, eventually giving the whole Device DNA. This project's Device DNA code is all located at the bottom of the file, where the primitive instantiation and actual reading of the values from the port is located. When the entire Device DNA has been read out into the dev_dna signal, the DNAReadDone signal will be set to '1' so the state machine can advance to the next state.

### Result Checking Script ###
Once the value is written by the whitelist checker IP to the memory-mapped BRAM, it can be checked by the processing system. The value is written to a location accessible by the processing system since at the moment it is easiest for the processing system to take action depending on if the whitelist succeeds or fails, as the system can be easily shut down with a bash command ("sudo poweroff" for example).
The result checking script is a Python script called during the startup process of the processing system that reads the value from the memory-mapped BRAM to see if the "success" or "failure" value has been written to the specified memory address by the whitelist checker IP. The code is located [here](https://github.gatech.edu/llerner3/vip/blob/master/brewery/Routines/testMMIO.py)

## Next Steps ##
The whitelist checker current writes to a memory address accessible by the processing system, and the processing system decides to shut down or continue booting based on the value it reads that was placed there by the IP. However, the memory address can be changed with a script, fabricating the result of the check. In the future the whitelist checker IP should directly tell the processing system to power down or continue booting in hardware instead of writing a value to the BRAM. This could possibly be done with this [Processing System Reset IP](https://www.xilinx.com/support/documentation/ip_documentation/proc_sys_reset/v5_0/pg164-proc-sys-reset.pdf), although it would take some more research to find out how to log the whitelist failure (most likely on a server since we would not have access to the rogue PYNQ board) before restarting the system.