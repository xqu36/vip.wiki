In a terminal run:

export XILINXD_LICENSE_FILE='2100@configlab.vip.gatech.edu'

export LM_LICENSE_FILE='2100@configlab.vip.gatech.edu'

source /opt/Xilinx/Vivado/2015.4/settings64.sh

source /opt/Xilinx/petalinux/petalinux-v2015.4-final/settings.sh

vivado &

To open minicom on configlab2 type: minicom -D /dev/ttyACM0

Note: To access this license server you must be on the ECE network, e.g. use "anyc.vpn.gatech.edu"