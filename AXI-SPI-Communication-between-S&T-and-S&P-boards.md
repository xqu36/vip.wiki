# AXI SERIAL PERIPHERAL INTERFACE

## Purpose
<p align="justify">
The purpose of this document is to inform the reader of the Serial Peripheral Interface and how it is currently being used in the Configurable Computing and Embedded Systems (CCaES) Vertically Integrated Projects (VIP) team. The reader should use this document when beginning any new SPI project in CCaES and reference or update it throughout their work.
</p>

## Serial Peripheral Interface
<p align="justify">
The Serial Peripheral Interface (SPI) is a standard communications protocol created by Motorola in the late 1980s [1]. It is a synchronous communication interface that sends and receives serial data across full-duplex lines. Full-duplex means that information can be sent and received at the same time. It is commonly used to connect short distance data transfer between microprocessors and sensors like RF transmitters, SD memory, and LCD screens. The standard SPI layout consists of a master device and one or more slave devices. Figure 1 shows a multi-slave configuration of an SPI network.
</p>

<p align="center">
[[images/security_images/SPI_example.png]]
</p>
<p align="center">
Figure 1. Multi-slave SPI Network
</p>

<p align="justify">
Each SPI device will have a synchronous clock (SCLK) line that will synchronize the data transmission to ensure correct bit streaming. The SPI master device will have a slave select (SSx) for each of the slave devices, while the slave devices will only have one SS input. When the master is ready, it will select from which slave to send or receive data. The actual information will be transferred across the master-out slave-in (MOSI) and master-in slave-out (MISO) ports. As described in the name, the data flows in singular directions across the MOSI and MISO ports but does so at the same time.
</p>

## Advance eXtensible Interface
<p align="justify">
The Advance eXtensible Interface (AXI) is a communication bus developed by ARM under the Advanced Microcontroller Bus Architecture (AMBA). AXI4 is the fourth generation of such buses. AXI4 (used in most CCaES designs) essentially allows the System-on-Chip (SoC) processor to communicate with any AXI4 enabled peripheral block while ensuring first-time-right data transfer between the various building blocks of the embedded system. Figure 2 shows a typical AXI master-to-slave connection.
</p>

<p align="center">
[[images/security_images/AXI_example.png]]
</p>
<p align="center">
Figure 2. Typical AXI layout.
</p>

<p align="justify">
The AXI master initiates all the read and write transactions. The AXI slave or slaves then agree to the transaction. This ‘handshake’ is then monitored by the AXI monitor to ensure proper data transfer. Any AXI enabled peripheral will be able to communicate with other AXI enabled peripherals with no need to rewire or reconfigure any of the internal routing of the SoC. This benefits all projects, ensuring rapid prototyping and quick turnover of new designs.
</p>

## Current Work

<p align="justify">
In CCaES, there is need to remove and reduce some security issues by implementing a second development board that will be able to control the flow of information to the main Sensors and Platforms (S&P) board. This board will be called the Security and Trust (S&T) board. With its deployment, the team can validate the information coming in and out of the S&P board. Also, the S&T board will be able to check the S&P board for activity to ensure it is working and, if not, be able to reboot the system. The code for this Health Monitor was developed in a previous semester but will need to be modified to be able to communicate over the AXI bus. The team would also like to implement a SIMON cypher block that will encrypt and decrypt any information coming into or out of the S&P board. The details of this SIMION block is discussed in another paper, but it too will need to be modified to communicate over the AXI bus. Similarly, any new design implemented on the programable logic can easily communicate with all the other blocks if modified to communicate over the AXI bus.
</p>

<p align="center">
[[images/security_images/NETWORK_example.jpg]]
</p>
<p align="center">
Figure 3. Intended layout of the S&T and S&P boards.
</p>

<p align="justify">
The work done this semester (FALL 2017) largely dealt with learning about the SPI communication protocol and implementing it inside the programable logic. Figure 3 shows a prototype of the intended layout of the two boards within the systems. The S&T master SPI module will select the S&P slave SPI module to send and receive data across the physical wires connecting the boards. When receiving data, the S&T board will encrypt any data before sending it through the AXI interconnect to be sent out on the network. Before sending data to the S&P board, the SIMON core will decrypt the information so the S&P board can use it.
</p>

### SPI Vivado Design
<p align="justify">
The first step in implementing the SPI was developing the block diagram within Vivado. Figure 4 shows the layout of the base build with just the Master SPI block. 
</p>

<p align="center">
[[images/security_images/BLOCK_example.png]]
</p>
<p align="center">
Figure 4. Block diagram of the master SPI module.
</p>

<p align="justify">
Once the SIMON and Health Monitor blocks are modified, they can easily be added in and connected through the AXI interconnect. This design was developed for the ZYBO development board with the ZYNQ Z7 System on Chip (SoC) processing system. Different considerations will have to be taken for boards without SoC capabilities to ensure proper processing occurs. Once the bitstream was generated, the hardware was exported and Xilinx’s Software Development Kit (SDK) was used to test the design. A second design was created which modified the initial design to act as a slave on a second ZYBO board. Again, the bitstream was generated, hardware exported, and the SDK was used to test it. Table 1 shows to which physical ports that the outputs are wired. They are the same on both boards but the names reflect for which mode the board is designed (i.e. port named mosi_master on master board and mosi_slave on slave).
</p>

<p align="center">
[[images/security_images/PORT_NAMES.png]]
</p>

### SPI Driver code
<p align="justify">
Xilinx provides several example programs using the SPI driver. One called xspi_selftest.c was used to test the hardware of each of the builds. They both passed on the first run of this code which indicated that the hardware was assembled correctly. Another example called xspi_polled_example.c was used to perform a loopback test in the master SPI module. Initially the test failed due to an error in the code. The loopback control option was not set after initializing the instance of the SPI. Once the loopback control mask was applied, the program ran as expected. These functions were developed in the xspi.c driver file. This example was then used as a base for a simple transfer between the two boards. Figure 5 shows a portion of the modified code that details the slave selection and transfer function calls. When the SPI is in polled mode, the global interrupts are disabled. This mode is simpler to execute but removes the ability to interrupt the transfer if something unexpected occurs. A third example called xspi_slave_polled_example.c was used for the slave board. It too puts the spi in polled mode. But instead of initiating a transfer as in the master SPI, it waits in a polled state until the mater initiates the transfer.
</p>

<p align="center">
[[images/security_images/MASTER_CODE_example.png]]
</p>
<p align="center">
Figure 5. Portion of the xspi_polled_example.c detailing the sample data and slave select and transfer functions
</p>

### Results
<p align="justify">
Once the boards were physically connected, the two example files were run on the respective boards. Sample data was written such that the send buffers on both boards were set to the same values to easily compare the values after transfer. The receive buffers were written with zeros to ensure no errant data was left there. On the first run, the transfer did not complete as expected. Using a minicom terminal for each board, print statements were used to troubleshoot the codes. The master was able to send and receive the correct number of bits, but the data received was all zeros. To ensure the receive buffer was actually being edited, the receive buffer was initialized to all ones. Again, the master sent and received the correct number of bits but received back all zeros. A digital multi-meter was used to ensure master was not in a false loopback mode. It had signal on the mosi, ss, and sclk ports as expected.
</p>

<p align="justify">
After some reading of the various functions in the SPI driver, it was determined that a potential cause of non-transfer could be to improper clocking. A function may need to be written for the slave to read the sclk signal while simultaneously transferring the data. There also may be issues with the ss signal. It was set to always select the slave (i.e. always sends the active signal) which may cause issues with the transfer function as it is written. More testing should be done on these features.
</p>

## Future Work
The next steps for this project will include:
* Using a logic analyzer to see if the data, clock rate, and slave select coming from the master board is valid.
* Tetsing, modifying, or writing clocking function for slave driver.
* Committing a successful transfer of data between master and slave boards.
* Writing a robust code to handle all SPI transfers, potentially using interrupts instead of polling.
* Modifying the Health Monitor, SIMON block, and other IP modules to interact over AXI.
* Determining how to connect SIMON block in-line with AXI interconnect and SPI module.
* Determining how to use encrypted data for health monitoring system. 