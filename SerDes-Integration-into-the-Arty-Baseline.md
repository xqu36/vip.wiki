# SerDes Integration into the Arty Baseline
## Configuring SelectIO for SerDes

In order to implement SerDes on the Arty board, we will be using Vivado's provided IP, the SelecIO interface, capable of implementing many different data transmission protocols.

For current purposes, we only care about three settings:data bus direction, serialization factor, and external data width.

Two SelectIO modules are needed; one with data bus direction set to input (the ISERDES), the other set to output (the OSERDES).
On both modules, serialization factor and external data width should be the same. In the current implementation, serialization factor is set to 8 while external data width is set to 1.

This means the ISERDES module will take in one byte and out put each bit sequentially onto a one-bit data line, while the OSERDES module will take in each bit at a time and convert them into one byte.

## Next Steps

The next goal is to determine the best way to connect the modules to the Artix-7 Microblaze soft-processor, and finally to have the modules operating independently, and instead communicating with corresponding modules on the main FPGA.