### Modifying U-Boot
While many features are available through configuration options, sometimes it is necessary to add custom commands to U-Boot. If the customized U-Boot source is then made available via a git repository, the PetaLinux build system can pull the latest version-controlled source directly from a specific git commit and incorporate it into the overall PetaLinux build. An example of a customized U-Boot is available on my GitHub: https://github.gatech.edu/jnifong3/u-boot-xlnx-custom

##### Using PetaLinux with a Custom U-Boot
In normal use, Petalinux builds U-Boot by copying the U-Boot source from a directory in the local Petalinux SDK installation. However, this limits PetaLinux to the current release's U-Boot source which may not have all of the needed functionality. The solution is to configure PetaLinux to use a remote git repository containing the U-Boot source code. This allows you to make edits to U-Boot, push them to a git repo, and then immediately recompile PetaLinux with the modified U-Boot. To do so, you must have the following:
* PetaLinux SDK *(tested with version 2015.4)*
* a working PetaLinux project *(tested with the [VIP-CC&ES project](https://github.gatech.edu/llerner3/vip))*
* a U-Boot source git repo *(tested with [my repo](https://github.gatech.edu/jnifong3/u-boot-xlnx-custom))*

Before doing anything else, make sure your environment is properly set up by running the following commands:
```
source /opt/pkg/petalinux-v2015.4-final/settings.sh
export GIT_SSL_NO_VERIFY=1 # run if you have issues cloning from Georgia Tech's GitHub
```
If you are using the VIP class' project, and you are using a fresh clone of the repository, then navigate to ```vip/fpga/build``` and run ```sh build.sh```, ensuring that the project directory is created. When the script is done, change into the root directory of the PetaLinux project (e.g. ```cd vip/fpga/sw/petalinux/zedboard-baseline```) and then enter the ```petalinux-config``` command. You will see a menu that looks like this:
![petalinux-config menu](images/security_images/petalinuxconfigmenuroot.PNG)
Navigate to the ```linux Components Selection --->``` submenu. Navigate to ```u-boot --->``` and select remote. A new menu, ```Remote u-boot settings --->``` will appear. Enter it and fill in the appropriate values for ```Remote u-boot git URL``` and ```Remote git TAG/Commit ID```. You can specify a local path in the first field, e.g. ```/home/jnifong3/Desktop/u-boot-xlnx-custom```, if needed, or a standard git url such as ```https://github.gatech.edu/jnifong3/u-boot-xlnx-custom```. If you've registered an SSH key with your repo, then instead use a URL like ```ssh://username@server/username/project.git``` to save you the trouble of typing your credentials multiple times. When not given a specific tag or commit, PetaLinux will default to the most recent commit to the master branch of the repository. Finally, return to the top-level menu (hit escape repeatedly and close any prompts). Navigate to ```u-boot Configuration --->```. Choose _other_ for ```U-boot config```. Finally, enter your desired build target. This must be a target in your U-Boot's configs folder. However, the name you enter in this menu leaves off the "_defconfig" that is part of the full file name from the configs directory. I use one called ```zynq_zed_smartcities``` that is really just a copy of ```zynq_zed```. **Save your changes using the arrow keys and enter** before exiting the menu.
PetaLinux is now configured to use custom U-Boot source code. When you make changes to the source, ensure that PetaLinux' copy reflects those changes by running ```petalinux-build -c u-boot -x mrproper``` and then ```petalinux-config -c u-boot```.
##### Adding U-Boot Commands
Commands can be added to U-Boot and selected for a configuration using the Kbuild system. Before doing anything else, navigate to the cloned U-Boot repository. Once at the root source directory, ```cd common && ls``` to see the commands already available. Adding a command consists of the following steps:

1. Write the command in C.
2. Add the command configuration option to the Kconfig.
3. Update the Makefile.
4. Test with ```petalinux-build -c u-boot```

###### Writing New U-Boot Commands
We will be using a dummy command (credit to [John Arrizza](http://arrizza.org/wiki/index.php/RPI_U-boot_Custom_command)) called ja to demonstrate how to add a new command to Xilinx's U-Boot. Start in the root directory of the U-Boot source code. All commands are contained in the common folder, so create a C source code file for your new command in that folder and start editing with ```vim common/cmd_ja.c``` For now, just copy the code from the link to John Arrizza's blog into the new file. To modify the name of the command, edit the last line of code starting with ```U_BOOT_CMD```. The rest of the work is now up to how you decide to implement your command.
###### Adding Command Options to Kconfig
These instructions use the same dummy ```ja``` command as before. Change the name wherever appropriate. Open up the ```common/Kconfig``` file in your editor and navigate to the line with ```menu "Boot timing"```. We will add a new menu here for all of our custom commands. To do so, add the following before the aforementioned line:
```
menu "Custom commands"
config CMD_JA
        bool "ja dummy command for proof-of-concept"
        help
          Includes support for the ja command from arrizza.org/wiki/index.php/RPI_U-boot_Custom_command
endmenu
```
This creates a new submenu under the ```Command line interface``` option from the main menu reached via ```petalinux-config -c u-boot``` and adds an option to enable/disable the ja command. Add other commands here as needed. If you do not want an option to be visible unless an option it depends upon is selected, then add an extra line to the config as follows:
```
config CMD_JA_DEPENDENT
        bool "a command that depends on the ja command"
        depends on CMD_JA
        help
          This is not very helpful.
```
###### Adding Commands to the Makefile
When commands are enabled in the Kconfig menu, they effectively define a build-environment variable called ```CONFIG_CMD_NAME``` and set its value to 'y'. The Makefile then checks to see if that variable is defined. If it is, then the source file associated with that configuration option will be compiled. In ```common/Makefile```, navigate to the line containing ```# Power``` and add your code above that. For each of the Kconfig options you have made for custom commands, add a line of the form ```obj-$(CONFIG_CMD_JA) += cmd_ja.o```. It may be convenient to groups all of these lines together under a comment such as ```Custom Commands```.
###### Testing New U-Boot Commands
After you have finished making changes to the Kconfig and the Makefile, commit them to git. If PetaLinux is using a remote repo, then also push your commit. Now, from within the PetaLinux project directory, run ```petalinux-build -c u-boot -x mrproper``` to get rid of any old source code. Then run ```petalinux-config -c u-boot``` to pull in the source from your recent git commit. Make sure your custom options are listed, enable them, save the configuration, and then build U-Boot with ```petalinux-build -c u-boot```. If there are new build errors, it means there is an error in the source file associated with the new options you just enabled. To figure out how to address the error, check ```petalinux_project_root_directory/build/build.log```. When you have managed to compile U-Boot with your new custom commands, issue ```cd petalinux_project_root_directory/images/linux```. If this directory does not already contain zynq_fsbl.elf, zedboard_baseline_wrapper.bit, and image.ub then generate them with ```petalinux-build```. Finally, create a new ```BOOT.bin``` with ```petalinux-package --boot --fsbl zynq_fsbl.elf --fpga zedboard_baseline_wrapper.bit --u-boot u-boot.elf```. Copy ```BOOT.bin``` over to an SD card. Prepare a ZedBoard to boot from SD and communicate over serial, then power it on and wait for the U-Boot prompt in your terminal. Enter ```help```and you should see your selected custom commands listed. Test the functionality of your commands at this point.

##### Issues
This is a running log of issues I have encountered while working on U-Boot and their resolutions when possible. In general, if you break U-Boot and are completely lost, configure PetaLinux to use a git release tag. All tagged releases have been confirmed to work on the ZedBoard.

* Despite no changes to hardware, something such as UART no longer works in U-Boot
  * This is probably a configuration issue. This can be fixed by going through your configuration and finding what is wrong, a manually intensive and difficult procedure. To speed it use the following command that will compare your current U-Boot configuration to a known working configuration. Run it from the top-level PetaLinux project directory:
  ```
  diff -y /PROJECT_TOP/subsystems/linux/configs/u-boot/config /PROJECT_TOP/build/linux/u-boot/download/u-boot-xlnx-custom/configs/zynq_zed_smartcities_defconfig
  ```
Your current config you are using to build will be shown on the left. Look for differences (indicated with a "|") and update your config where it differs using a text editor or ```petalinux-config -c u-boot```. Then recompile and test.

##### TL;DR
__Rebuild U-Boot after Pushing Changes__

1. ```petalinux-build -x mrproper -c u-boot``` clears out the old source
2. ```petalinux-build -c u-boot``` pulls in the new source and builds
3. ```petalinux-boot --qemu --u-boot``` opens up the freshly-compiled U-Boot in QEMU. Alternatively, change to the images/linux directory of the PetaLinux project and create a new BOOT.bin with ```petalinux-package --boot --fsbl zynq_fsbl.elf --fpga zedboard_baseline_wrapper.bit --u-boot u-boot.elf``` and copy it over to your SD card.
~~NOTE: I have no idea how to exit qemu once launched. If you can't figure it out either, try ```myvar=$(pgrep qemu) && kill $myvar```. DO NOT DO THIS AS SUDO!!!~~ To exit QEMU type ctrl-a + x