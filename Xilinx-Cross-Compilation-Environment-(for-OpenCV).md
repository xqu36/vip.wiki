# WIP


> __Note: Currently this environment is present on GTRI's configlabserver, at 250 14th St.__

So you want to build-a-binary for a Xilinx ARM chip? Stay a while and listen.

### Need-to-Know

##### Compilers

This is NOT an exhaustive guide, just a pace car for the rest of this article. A compiler is a program that takes your (in this example) `.cpp` files and creates a executable program out of it, to be run on the command line (`./executable`). An executable is a linkage of object (`.o`) 

##### Libraries

In order to build a binary, you need the libraries your code depends on. On Linux, these can be found myriad places; but most commonly `/usr/lib`, `/usr/local/lib`, or even just `/lib`. The files found in these directories are called _shared object files_, or `.so` files. These are files that are dynamically linked to executables, and contain symbols and methods you use in everyday coding. When you use a standard function in C, say `printf()`, chances are that function is located in `/usr/lib/libc.so`, automatically included by your compiler, `gcc`.



##### Utilities
