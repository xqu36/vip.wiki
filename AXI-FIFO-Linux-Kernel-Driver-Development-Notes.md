# Table of Contents #

1. [Xilinx AXI Streaming FIFO Device Driver Development](General-Design-Setup-Instructions#xilinx-axi-streaming-fifo-device-driver-development)
 2. [Linux Character Device Driver Basics](#linux-character-device-driver-basics)
 3. [Understand AXI FIFO User Manual](#understand-axi-fifo-user-manual)
 4. [Structure of the Existing Code](#structure-of-the-existing-code)
 5. [AXI FIFO Driver Testing](#axi-fifo-driver-testing)
 6. [Current Stage and Future Work](#current-stage-and-future-work)
 6. [General Reference](#general-reference)



# Xilinx AXI Streaming FIFO Device Driver Development #
 (Reference Issue: [Research Linux Kernel Driver Implementation for AXI Streaming FIFO # 73](https://github.gatech.edu/llerner3/vip/issues/73))

## Linux Character Device Driver Basics ##

The canonical resource for Linux Kernel Driver development is the LDD3 book. Although this resource is targeted to the Linux 2.6 kernel, it is still highly relevant to our Linux 4.0 kernel in Petalinux 2015.4. There may be a few changes to implementation details, however the spirit and general structure remains the same. This specific chapter from LDD3 will tell you about the basic components in a character device driver:

https://lwn.net/Kernel/LDD3/


### As an exercise: ###

http://derekmolloy.ie/writing-a-linux-kernel-module-part-1-introduction/

http://derekmolloy.ie/writing-a-linux-kernel-module-part-2-a-character-device/

### Xilinx Training for Linux Device Driver ###
 
Here is a slide deck given during Xilinx Training specifically for Linux Device Driver development. It specifically discusses Driver Development within Petalinux (which is the Operating System we are using). It also discusses character device files which is the type of driver we will want to implement.


https://forums.xilinx.com/xlnx/attachments/xlnx/ELINUX/11786/2/drivers-sessions1-2-public.pdf


## Understand AXI FIFO User Manual ##

http://www.xilinx.com/support/documentation/ip_documentation/axi_fifo_mm_s/v4_1/pg080-axi-fifo-mm-s.pdf


### How to understand the user manual? ###
 
#### Understand the Design Flow ####

It’s important for you to understand the general design flow before developing the driver. The entire design flow is specified in the "Programming Sequence" section, starting on page 36 in the user manual. It's provided as pseudo code that goes through "Power-up", "Transmit a Packet" and "Receive a Packet". The pseudo code looks at FIFO functionalities from a high-level and can then be implemented by the functions written to access low-level addresses in the FIFO module. 

#### Understand the Register Space ####

A list of register names and descriptions are listed in "Register Space" section, on page 20 of the user manual. Each register is 32 bit long and each bit serves different functionalities. Individual register's bit definition and access right are defined and explained on the following pages.

## Structure of the Existing Code ##

### Streaming FIFO Declaration and Initialization ###

strfifo_local is the structure that contains important properties such as device base memory location, device pointer, data length, FIFO depth and etc. To make the driver more versatile, user can add in the functionalities like linked list, spin lock, miscdevice and etc. In the current version of driver, these extra functionalities are included in the strififo structure, but have not yet been implemented successfully.


### File Operation Setup and Definition(open, read, release, write and etc.) ###
Definition is near the bottom of the code.

1. Device opening and closing
The file_operations structure is defined in linux/fs.h, and holds pointers to functions defined by the driver that perform various operations on the device. Each field of the structure corresponds to the address of some function defined by the driver to handle a requested operation. For a Streaming FIFO, the abilities to open, release, read and write are required operations.
2. Device reading and writing
The read and write functions are not finished. Read function should read from received data memory location by calling read_buffer function. Similarly, write function should write to the transfer data memory location by calling write_buffer function. Read_buffer and write_buffer are implemented in RX function section and TX function section. 

Here is a good starting point for read and write function. The following code block is from the reference code for this project:
```
ssize_t axi_fifo_write(struct file *filep, const char *buffer, size_t len,
		loff_t *offset)
{
	int xfer_len;
	static struct axi_fifo_dev *sdev;
	sdev = filep->private_data;
	if(sdev == NULL)
		return -ENODATA;
	
	if(copy_from_user((int*)buffer, (int*)sdev->txbuffer, xfer_len)){
		printk(KERN_ERR "copy_from_user() failed\n");
		return -EFAULT;
	}
	
	xfer_len = xfer_len/sizeof(int);

	axi_fifo = sdev;
	axi_fifo_write_buffer(axi_fifo->txbuffer, axi_fifo->tdest, xfer_len);

	return (xfer_len*sizeof(int));
}

ssize_t axi_fifo_read(struct file *filep, char __user *buffer,
		size_t len, loff_t *offset)
{
	
	int xfer_len, retval;

	struct axi_fifo_dev *sdev = filep->private_data;
	if(sdev == NULL)
		return -ENODATA;
	
	xfer_len = (int)(len);
	xfer_len = len/sizeof(int);
	if(xfer_len > sdev->fifo_depth)
		xfer_len = sdev->fifo_depth;

	retval = xfer_len*sizeof(int);

	axi_fifo = sdev;

	// read axi-fifo - copy to user if sucess
	if(axi_fifo_read_buffer(axi_fifo->rxbuffer, axi_fifo->tdest, xfer_len) 
			== XFER_SUCCESS) 
	{
		if(copy_to_user((int*)buffer, (int*)sdev->rxbuffer, retval)){
			printk(KERN_ERR "copy_to_user() failed\n");
			return -EFAULT;
		}
	}

	return retval;
}
```
Reference: https://github.com/guillaumeWBres/axi_fifo/blob/master/kernel/axi_fifo.c



### IRQ Functions ###

* These functions can be used to read from or write to specific bits in IRQ register.
* “printIRQmask” can be later on used to print specific register values for debugging purposes.

### TX Functions ###

* “fill_tx_fifo” checks whether TDFD has enough memory. If TDFD does have enough memory, the function writes to TDFD. Otherwise, only write the amount of data that can be fit into the space available.
* “strfifo_write_buffer” function is created based on the “programming sequence” in the user manual. Basically, the function ensures that data can be transferred to the data buffer in FIFO driver before initiating the transmission process.

**In strfifo_write_buffer:**
After setting the irq status to “transfer complete” mode, “init_completion” is called to ensure other irq requests will not ultimately lead to corrupted data. “set_tx_len” officially fires the transmission process

```
set_tx_tdest_address(tdest);
init_completion(&strfifo->comp); //wait for next IRQ," done" set to 0	
set_tx_len(len_xfered); // set the actual transmit length, and start the transmission
wait_for_completion(&strfifo->comp); 
spin_lock_irqsave(&strfifo->mlock, flags);
// check if IRQ_TC_COMPLETE is the only flag received
if(strfifo->irq_mask == IRQ_TC_MASK)
	rc = XFER_SUCCESS;		
else 
{
	printk(KERN_ERR "strfifo xfer failed\n");
	printIRQmask(strfifo->irq_mask);
	status = TX_FAILED;
}
spin_unlock_irqrestore(&strfifo->mlock, flags);
```

### RX Functions ###
* "read_rx_fifo" reads the data in the received data register. Improvement has to be made to make sure that the received packet size matches the transmitted packet size
* "strfifo_read_buffer" implemented the pseudo-code in the "programming sequence" section of the user manual. In summary, this function checks whether there is a "receive complete" irq. If there is, it then checks the data length, data destination and ensures that there's no other irq request received. It then fetches the data in the receive-data memory location and ensures that all the data has been fetched at the end of the function.

### Platform Driver Setup ###
* Probe function initializes the Streaming FIFO module by assigning a major number for the device driver, registering the device class. In addition, the function gets iospace and IRQ for the driver, which has been implemented by Xilinx by default.
* Remove function deallocates the IRQ, kernel memory space allocated for the device driver.


### Init & Exit ###
* Init function prints kernel statement on terminal upon successful initiation of the driver. 
* Exit function removes the device, unregister the device class, remove the device class, and unregister the major number.

## AXI FIFO Driver Testing ##
TBA

## Current Stage and Future Work ##
The general structure for the Streaming FIFO has been created, but the existing code has not been successfully compiled and tested on a machine. A lot of the functions are not completed (or are omitted)and some contain only pseudo code due to time constraint. 

The existing code was developed based on the the example here: https://github.com/guillaumeWBres/axi_fifo/blob/master/kernel/axi_fifo.c

However, **the reference code is not working** and the developer did not strictly follow the guidelines in the user manual. Keep in mind that the application of spin_lock, completion, linked_list, miscdev and etc. can be confusing for the students who have no experience with kernel development before. Therefore, sticking to the steps specified in programming sequence and creating a really basic driver would be a good starting point. Later on, extra features can be added in to enhance the performance of the driver.

## General Reference ##

Product documentation for AXI Steaming FIFO:

http://www.xilinx.com/support/documentation/ip_documentation/axi_fifo_mm_s/v4_1/pg080-axi-fifo-mm-s.pdf

Character Device Driver Tutorials:

http://free-electrons.com/doc/training/linux-kernel/linux-kernel-slides.pdf

http://derekmolloy.ie/writing-a-linux-kernel-module-part-1-introduction/

http://derekmolloy.ie/writing-a-linux-kernel-module-part-2-a-character-device/

Miscellaneous:

completion tutorial: https://www.kernel.org/doc/Documentation/scheduler/completion.txt

Definition Lookup: https://lxr.missinglinkelectronics.com/linux+v4.0/+search