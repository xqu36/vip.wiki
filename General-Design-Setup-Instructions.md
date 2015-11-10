
## SD Card Setup

[See Basic Board Boot Setup](Basic-Board-SD-Boot-Setup#sd-card-setup)

##Building a Kernel using Petalinux Tools

## Ethernet Setup

Before the ethernet port can be used on the ZedBoard the default device tree must be edited to add the phy0 device. When working in a petalinux project, the .dts file can be found under the directory '/subsystems/linux/configs/device-tree/'. **You must add the new entry into the system-top.dts file. All other .dts files will revert back to their default state when building the linux kernel.** Add the following to the system-top.dts file:


    &gem0 {
    phy-handle = <&phy0>;
    phy-mode="rgmii-id";
    ps7_ethernet_0_mdio: mdio {
    phy0: phy@0 {
    compatible = "marvell,88e1510";
    device_type = "ethernet-phy";
    reg = <0>;
    };
    };
    };

Once the device tree is up-to-date, rebuild the kernel using the petalinux-build command, and repackage the BOOT.bin and Image.ub files if necessary.

