# Xilinx SDK: Hello World Tutorial [Completed]

#### Tutorial
- [Vivado Hello World Tutorial](http://ece-research.unm.edu/jimp/codesign/Vivado/VivadoHelloWorldTutorial.pdf)
- [Hello World in 5 Minutes](http://www.xilinx.com/training/zynq/hello-world-in-5-minutes-using-xilinx-sdk.htm) (Not recommended, although may be used as a reference)

#### References
- [Zynq Design from Scratch: Part 11](http://svenand.blogdrive.com/archive/170.html#.Vl_u9WwVhBc)
- [Zynq Design from Scratch: Part 10](http://svenand.blogdrive.com/archive/169.html#.Vl_vWWwVhBc)
- [Zedboard Hardware User Guide](http://zedboard.org/sites/default/files/ZedBoard_HW_UG_v1_1.pdf)

## Abstract
The purpose of this document is to outline the process and address issues that have surfaced while working through the Xilinx SDK Hello World Tutorial.

The Hello World tutorial provided in the link above is intended to teach users how to create a simple application using the application templates provided in the SDK. The tutorial walks through the process of creating a Zynq-7000 processor base design, editing source code, running the Xilinx System Debugger, and generating "Hello World!".

## Hello World Tutorial
#### Requirements
- Vivado with Xilinx SDK
- Zedboard

#### Part 1: Building a Zynq-7000 Processor Hardware
Part 1 of this tutorial steps through the process of creating a Zynq-7000 processor base design and export the hardware to SDK. After creating an IP integrator design, customizing instantiated IP, and running connection automation, the IP integrator subsystem should look like: 

![Zynq base design](https://i.imgur.com/MOi3KsD.png)

Once completed creating the base design, generating HDL files for the design, implementing the design, and generating the bitstream,  connect the board to the local machine via USB cable to program the board.  You will need to have JTAG access to the board in order to interact with it in SDK. There is an Micro USB port for the onboard USB-JTAG interface since the Zedboard provides a built-in USB/JTAG interface from Diligent.  Make sure that the USB cord is plugged into the appropriate Micro USB port. The correct Micro USB port is labeled J17 and circled on the board shown below.

![J17 Port](https://i.imgur.com/NmEbOBe.jpg)

In addition to connecting to the correct Micro USB port, make sure that the Zedboard is set up to boot via JTAG. The MIO[3], MIO[4], MIO[5] jumpers on the Zedboard should be set to '0'. Please refer to the table below.

![Zedboard Configuration Modes](https://i.imgur.com/O8dojHg.png)

Before exporting to SDK, check the connectivity of the board. The connectivity can be verfied through Vivado's "Hardware Manager" or through the SDK. Export SDK to hardware and launch SDK from inside Vivado.


#### Part 2: Building Zynq-7000 Processor Software 
Part 2 of this tutorial steps through the process of building an embedded software project that outputs "Hello World!".

After creating a new application project from the Hello World template provided by the SDK,configure the JTAG port in order to run the Hello World application. Make sure that in this step that a USB cable is connect to the UART port of the Zedboard. Note that when selecting Xilinx Tools -> Configure JTAG Settings, the following window will appear.

![Configure JTAG Settings](https://i.imgur.com/1Aq3bQ1.png)

Instead of selecting Configure JTAG Settings, select Local in Target Connection to specify connection and properties. The Target Connection window should be located at the bottom left corner. 

![target connection](https://github.gatech.edu/github-enterprise-assets/0000/3272/0000/0764/221b4026-9a8a-11e5-851e-356cdb4e8e21.png)

Once the JTAG port is configured, notice that under **Console** "Process STDIO not connected to console" appears. Instead of setting the terminal, use minicom to communicate with the device. Note that one of the USB cord should be plugged into the UART Micro-USB port on the board. Proceed to program the board and "Hello World" should appear in minicom.

![hello_world](https://github.gatech.edu/github-enterprise-assets/0000/3272/0000/0763/ddedbd9e-9a88-11e5-8d33-889a43e1fe1e.png)

#### Next Step
After completing this tutorial, the next step is to complete:

[System Memory Run Time Integrity and Authentication Check(Not Started)](http://www.xilinx.com/support/documentation/application_notes/xapp1225-rtic.pdf)