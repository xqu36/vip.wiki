There are a few ways you can access Vivado:

- Use the Configlab computer in the VIP room

Once you have logged in, simply run:

`source /opt/Xilinx/Vivado/2015.4/settings64.sh` (for Vivado 2015.4)

or

`source /opt/Xilinx/Vivado/2016.4/settings64.sh` (for Vivado 2016.4)

`vivado &`

- SSH into Configlab computer

- Use the Virtual Machine

See [this guide](getting_started_vm.md) to download the VM image and get it running. Then run the source command above for 2015.4 (the VM doe not have 2016 installed) and then `vivado &`.

- Install Vivado on your own machine

Download Vivado 2016.4 [here](https://www.xilinx.com/support/download.html) and install it. Then open the license manager in Help -> Manage License... in the top ribbon. In Manage License Search Paths, put 2100@configlab.vip.gatech.edu in XILINXD_LICENSE_FILE and LM_LICENSE_FILE. Close and restart Vivado.


Note: If you make a project on a certain version of Vivado, make sure to keep using that version to work on the project, or else you will likely run into errors.
