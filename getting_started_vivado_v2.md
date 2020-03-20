# Vivado Native Install and Getting Started (Linux)

This guide will show you how to install Vivado natively on your Linux machine and get the license to work. You can also download the Windows version, but the specifics will not be included. Set aside one or two hours to do this, the download is large and the install takes a while.

It is best to install Vivado on your native machine rather than using the VM, since the VM is extremely slow when synthesizing designs. To install it, first download Vivado 2015.4 web installer from
[here](https://www.xilinx.com/support/download/index.html/content/xilinx/en/downloadNav/vivado-design-tools/2015-4.html).
Download the web install (it is <100MB), and not something else. **Download 2015.4 and not the latest one to avoid running into problems.** You will need to make an account to download. Remember the password because it will ask during installation.

Once you download the file, open terminal and navigate to its location and run these commands:

`chmod +x <name_of_file>`

`./<name_of_file>`

The first command makes the file you downloaded an executable, and the second command actually executes it. Once it opens, it might ask you to install the newest version instead. Just hit continue. Type in your account details and keep "Download and Install Now" option selected. Hit next, agree to all the terms, and continue. Select Vivado HL System Edition and continue.

Configure the screen like this:

![alt text](images/general_design/getting_started_vivado_v2/vivado_install_options.png "Vivado Installer Options")

Continue and keep the default settings for the installation path. Let the download and install process run (this will take a while).

After it is finished, the Vivado license manager should pop up. Just close it, and instead run these commands:

`export XILINXD_LICENSE_FILE='2100@configlab.vip.gatech.edu'`

`export LM_LICENSE_FILE='2100@configlab.vip.gatech.edu'`

`source /opt/Xilinx/Vivado/2015.4/settings64.sh`

`source /opt/Xilinx/petalinux/petalinux-v2015.4-final/settings.sh`

`vivado &`

Don't worry if the petalinux command doesn't work. It will after you actually install petalinux -- tutorial is in [General Design Setup Instructions](https://github.gatech.edu/llerner3/vip/wiki/General-Design-Setup-Instructions#installing-petalinux)

**You must be connected to the Georgia Tech Network.** The first two commands point Vivado to licensing files that are on the GT network, which is why you need to be on campus internet or use the GT VPN. If you don't know how to do this, follow [this](https://faq.oit.gatech.edu/content/how-do-i-install-campus-vpn) guide.

After running those commands in the terminal, Vivado should start and be fully licensed. You'll need to run all 5 of these commands every time you want to run Vivado.
