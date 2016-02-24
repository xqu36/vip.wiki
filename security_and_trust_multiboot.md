## Multiboot-Enabled FSBL
By default, the Xilinx-created First Stage Bootloader does not support multiboot mode. So, we will use the Xilinx SDK to create a new FSBL project and then add our own logic to the source code. This code is in the repository  under fpga/sw/apps/iFSBL on the multiboot branch of jnifong3/vip. Clone that repository and follow the instructions in #5 to import the hardware and create a BSP. Ensure that the SDK project builds.

We are now ready to customize the FSBL. To start, we must write to the processor configuration registers. There is a file, fsbl_hooks.c, that contains pre-defined functions for running user logic at various points in the boot process. The initial FSBL will eventually handle firmware updates, so it is important we do not need to enable multiboot until the initial FSBL has almost entirely finished its execution. One of the functions in fsbl_hooks.c, FsblHookBeforeHandoff, is run at this point so that is where changes will be made to enable multiboot. Add the following code to the function:
```
CODE TO BE INSERTED HERE
```