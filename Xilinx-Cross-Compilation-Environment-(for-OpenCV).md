> __Note: Currently this environment is only present on GTRI's configlabserver, at 250 14th St.__

### Table of Contents

1. [Need-to-Know](#need-to-know)

2. [Cross-Compiling your OpenCV Application](#cross-compiling-your-opencv-application)
***
So you want to build-a-binary for a Xilinx ARM chip? Stay a while and listen.

### Need-to-Know

##### Utilities Needed

* `arm-xilinx-linux-gnueabi-` toolchain. See Petalinux/Xilinx SDK. This includes (but is not limited to):
  * `arm-xilinx-linux-gnueabi-gcc`
  * `arm-xilinx-linux-gnueabi-g++`
  * `arm-xilinx-linux-gnueabi-ld`
  * `arm-xilinx-linux-gnueabi-strip`
  * and more
* `pkg-config`
* `objdump`
* `ldconfig`
* Other general utilities, such as `ln`.

##### Compilers

This is NOT an exhaustive guide, just a pace car for the rest of this article. A compiler is a program that takes your (in this example) `.cpp` files and creates a executable program out of it, to be run on the command line (`./executable`). An executable is a linkage of _object (`.o`) files_, linked together by the program `ld`. The flow is as follows:

```
[main.cpp, function.cpp] --{compiler}--> [main.o, function.o] --{linker}--> [executable]
```
Now that we are on the same page about object files, let's take a look at libraries.

##### Libraries

Libraries are _shared object files_, or `.so` files. In order to build a binary, you need the libraries your code depends on. On Linux, these can be found myriad places; but most commonly `/usr/lib`, `/usr/local/lib`, or even just `/lib`. These are files that are dynamically linked to executables, and contain symbols and methods you use in everyday coding. When you use a standard function in C, say `printf()`, chances are that function is located in `/usr/lib/libc.so`, automatically included by your compiler, `gcc`. To put things simply (perhaps _too_ simply, the following may not be extremely accurate), including the `.so` libraries is analogous to having the source code for those functions in with your code via an `#include` statement. So as a summary, You compile an executable binary using your source code (`.cpp`), and the executable is linked to `.so` shared object libraries that you point it to.

##### Cross Compiling

When an executable is compiled, it is compiled specifically to that machine's architecture, whether that be 64-bit x86, or 32-bit ARM (embedded). We do our development on x86 processors, but the node architecture is 32-bit ARM. Because of that, you cannot use your computer's `gcc/g++` to compile code for deployment, but must use the Xilinx-provided `arm-xilinx-linux-gnueabi-g++` program. This will _cross-compile_ your code for use on the ARM architecture! But... what about those pesky libraries? Well, the bad news is that you need to cross-compile those too. There will be a step-by-step guide on this page to inform you as to how to do this.

Once your libraries are cross-compiled, they need to be on the node themselves. In our case, we download ARM's precompiled ARM libraries via `apt-get install`. 
> While it may be possible to then copy those libraries over to your development environment, and cross-compile your executable with those, it is generally good form to know how to cross-compile a library from source code.

### Cross Compiling your OpenCV Application

Now with that background out of the way, here are helpful steps on how to cross-compile your own ARM executable with OpenCV.

##### Dependencies


