### Modifying U-Boot
While many features are available through configuration options, sometimes it is necessary to add custom commands to U-Boot. If the customized U-Boot source is then made available via a git repository, the PetaLinux build system can pull the latest version-controlled source directly from a specific git commit and incorporate it into the overall PetaLinux build. An example of a customized U-Boot is available on my GitHub: https://github.gatech.edu/jnifong3/u-boot-xlnx-custom

##### Using PetaLinux with a Custom U-Boot
In normal use, Petalinux builds U-Boot by copying the U-Boot source from a directory in the local Petalinux SDK installation. However, this limits PetaLinux to the current release's U-Boot source which may not have all of the needed functionality. The solution is to configure PetaLinux to use a remote git repository containing the U-Boot source code. This allows you to make edits to U-Boot, push them to a git repo, and then immediately recompile PetaLinux with the modified U-Boot. To do so, you must have the following:
* PetaLinux SDK *(tested with version 2015.4)*
* a working PetaLinux project *(tested with the [VIP-CC&ES project](https://github.gatech.edu/llerner3/vip))*
* a U-Boot source git repo *(tested with [my repo](https://github.gatech.edu/jnifong3/u-boot-xlnx-custom))*

Before doing anything else, make sure your environment is properly set up by running the following command:
```
source /opt/pkg/petalinux-v2015.4-final/settings.sh
```
If you are using the VIP class' project, and you are using a fresh clone of the repository, then navigate to ```vip/fpga/build``` and run ```sh build.sh```, ensuring that the project directory is created. When the script is done, change into the root directory of the PetaLinux project (e.g. ```cd vip/fpga/sw/petalinux/zedboard-baseline```) and then enter the ```petalinux-config``` command. You will see a menu that looks like this:
![petalinux-config menu](images/security_images/petalinuxconfigmenuroot.PNG)
Navigate to the ```linux Components Selection --->``` submenu. Navigate to ```u-boot --->``` and select remote. A new menu, ```Remote u-boot settings --->``` will appear. Enter it and fill in the appropriate values for ```Remote u-boot git URL``` and ```Remote git TAG/Commit ID```. You can specify a local path in the first field, e.g. ```/home/jnifong3/Desktop/u-boot-xlnx-custom```, if needed. When not given a specific tag or commit, PetaLinux will default to the most recent commit to the master branch of the repository. **Save your changes using the arrow keys and enter** before exiting the menu.
PetaLinux is now configured to use custom U-Boot source code. When you make changes to the source, ensure that PetaLinux' copy reflects those changes by running ```petalinux-build -c u-boot -x mrproper``` and then ```petalinux-config -c u-boot```.
##### Adding U-Boot Commands
Commands can be added to U-Boot and selected for a configuration using the Kbuild system. Before doing anything else, navigate to the cloned U-Boot repository. Once at the root source directory, ```cd common && ls``` to see the commands already available. Adding a command consists of the following steps:

1. Implement the command in C.
2. Add the command configuration option to the Kconfig.
3. Update the Makefile.
4. Test with ```petalinux-build -c u-boot```