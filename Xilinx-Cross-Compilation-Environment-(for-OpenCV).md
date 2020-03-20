> __Note: Currently this environment is only present on GTRI's configlabserver, at 250 14th St.__

### Table of Contents

1. [Need-to-Know](#need-to-know)

2. [Cross-Compiling your OpenCV Libraries](#cross-compiling-your-opencv-libraries)

3. [Cross-Compiling your Binary](#cross-compiling-your-binary)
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
* `cmake` and `ccmake`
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

### Cross Compiling your OpenCV Libraries

Now with that background out of the way, here are helpful steps on how to cross-compile your own ARM executable with OpenCV.

##### Dependencies

Your OpenCV program will have quite a few dependencies. Most of them will have been taken care of on the node already. However, some of them will need to be compiled from source. They are as follows:
* x264
* ffmpeg
* OpenCV

##### x264

First, we will remove any version of `x264` you already have on your system.

`sudo apt-get remove libx264-dev`

Then, get and unpack the source code:

`wget ftp://ftp.videolan.org/pub/videolan/x264/snapshots/x264-snapshot-20120528-2245-stable.tar.bz2`

`tar xvf x264-snapshot-20120528-2245-stable.tar.bz2`

`cd x264-snapshot-20120528-2245-stable`

Now to configure and make:

`./configure --enable-static --enable-shared --enable-pic`

`make`

`sudo make install`

##### FFmpeg

> __NOTE: If the `make` and `make install` portions of this are not functional, consider reinstalling `x264` via `sudo apt-get install x264`__

Before we get FFmpeg, let's make sure its dependencies are satisfied. Most should be, but go ahead and 

`sudo apt-get install yasm`

before we start. Now - Similar procedure as above. Download the source listed here to keep parity with our deployment boxes.

`wget http://ffmpeg.org.releases/ffmpeg-0.11.1.tar.bz2`

`tar xvf ffmpeg-0.11.1.tar.bz2`

`cd ffmpeg-0.11.1`

Much longer `configure` command:

`./configure --enable-gpl --enable-libfaac --enable-libmp3lame --enable-libopencore-amrnb --enable-libopencore-amrwb --enable-libtheora --enable-libvorbis --enable-libx264 --enable-libxvid --enable-nonfree --enable-postproc --enable-version3 --enable-x11grab --enable-shared --enable-pic`

The `--enable-shared` is particularly important here; it is what allows these libraries to be compiled and used for ARM OpenCV.

`make`

`sudo make install`

Now finally, to make it accessible/visible: 

```
export LD_LIBRARY_PATH=<local path>/lib:${LD_LIBRARY_PATH}
export C_INCLUDE_PATH=<local path>/include:${C_INCLUDE_PATH}
export CPLUS_INCLUDE_PATH=<local path>/include:${CPLUS_INCLUDE_PATH}
```

##### OpenCV

Time for the main course.

```
wget http://sourceforge.net/projects/opencvlibrary/files/opencv-unix/2.4.9/opencv-2.4.9.zip
unzip opencv-2.4.9.zip
cd opencv-2.4.9 && mkdir build && cd build
```

Now insert the following into a file named `toolchain.make`:

```
set( CMAKE_SYSTEM_NAME Linux )
set( CMAKE_SYSTEM_PROCESSOR arm )
set( CMAKE_C_COMPILER arm-xilinx-linux-gnueabu-gcc )
set( CMAKE_CXX_COMPILER arm-xilinx-linux-gnueabi-g++ )
set( CMAKE_INSTALL_PREFIX /usr/arm-xilinx-linux-gnueabi )
set( CMAKE_FIND_ROOT_PATH /usr/arm-xilinx-linux-gnueabi )
```

From here use `cmake`.

`cmake -D CMAKE_TOOLCHAIN_FILE=toolchain.make -D BUILD_opencv_nonfree=OFF .`

Now use `ccmake .` to customize your making process. As per Xilinx's suggestions for dependencies, turn off building of the following:

* WITH_1394
* WITH_CUDA
* WITH_CUFFT
* WITH_EIGEN
* WITH_GSTREAMER
* WITH_GTK
* WITH_JASPER
* WITH_JPEG
* WITH_OPENEXR
* WITH_PNG
* WITH_PVAPI
* WITH_QT
* WITH_TBB
* WITH_TIFF
* WITH_UNICAP
* WITH_V4L
* WITH_XINE

After the configuration is done, 

`make && sudo make install`

At this point, you may see errors coming form now being able to find `ffmpeg` libraries (`libavutil`, `libswscale`, etc). I solved this by `cp`ing all libraries starting with `libav*` and `libsw` to the OpenCV src folder in `build/lib`.

After this step, a cross-compiled version of OpenCV should be resident on your computer. In OpenCV's `build/unix-install` folder, you can see a file named `opencv.pc`. This file is necessary for linking the correct libraries when you are trying to compile a binary with these libraries. Rename it with a quick `mv opencv.pc opencv-arm.pc`. This is a `pkg-config` file, from which the program `pkg-config` will extract info about the libraries. To install it, 

`sudo cp opencv-arm.pc /usr/lib/pkgconfig/opencv-arm.pc`

Now this file can be accessed via `pkg-config`, to be used soon. To test, try two commands and observe the output:

* `pkg-config --cflags opencv-arm`
* `pkg-config --libs opencv-arm`

### Cross Compiling your Binary

##### Building the binary

This guide assumes you are familiar with compiling a binary with Makefiles. This will therefore be a guide to modifications of an existing Makefile.

First, use the correct compiler. Replace

`CC=g++` or `CC=gcc`

with

`CC=arm-xilinx-linux-gnueabi-g++` or `CC=arm-xilinx-linux-gnueabi-gcc`

respectively. Next, to the `CFLAGS` variable:

`CFLAGS="pkg-config --libs opencv-arm" -std=c++0x`

> __NOTE: Replace the quotes (") with backticks (`), located above TAB on your computer.__

Add `-std=c++0x` only if you're using C++. Two more variables:

```
LIBS="pkg-config --libs opencv-arm"

LIBDIR=  "pkg-config --libs libavcodec" \
          "pkg-config --libs libswscale" \
          "pkg-config --libs libavutil" \
          "pkg-config --libs libavformat"
```

These are all quality of life variables. In order to use them to compile, reference them in the actual compile command in the Makefile. Example Makefile below.

```
CC=arm-xilinx-linux-gnueabi-g++
CFLAGS=`pkg-config --cflags opencv-arm` -std=c++0x
LIBS=`pkg-config --libs opencv-arm`
LIBDIR=   `pkg-config --libs libavcodec` \
          `pkg-config --libs libswscale` \
          `pkg-config --libs libavutil` \
          `pkg-config --libs libavformat` \
          #`pkg-config --libs libavfilter` \
          #`pkg-config --libs libswresample`
          #`pkg-config --libs libavdevice`
OBJDIR=.obj

SOURCES=segmentation.cpp vidstab.cpp utils.cpp ccomp.cpp pclass.cpp peddetect.cpp

TARGETS=segmentation

$(OBJDIR)/%.o: %.cpp
        @mkdir -p $(OBJDIR)
        $(CC) -c -o $@ $^ $(CFLAGS)

.PHONY: all
all: $(TARGETS)

segmentation: $(OBJDIR)/segmentation.o $(OBJDIR)/vidstab.o $(OBJDIR)/utils.o $(OBJDIR)/ccomp.o $(OBJDIR)/pclass.o $(OBJDIR)/peddetect.o
        $(CC) $(CFLAGS) -o segmentation $(OBJDIR)/segmentation.o $(OBJDIR)/vidstab.o $(OBJDIR)/utils.o $(OBJDIR)/ccomp.o $(OBJDIR)/pclass.o $(OBJDIR)/peddetect.o $(LIBS) $(LIBDIR)

.PHONY: clean
clean: ; rm -rf $(OBJDIR) $(TARGETS) *.log
```

If all goes well, you should have a 32-bit ARM ELF binary! Verify this with the `file` command:

`file [binary name]`

Output should look something like this:

`[binary name]: ELF 32-bit LSB  executable, ARM, EABI5 version 1 (SYSV), dynamically linked (uses shared libs), for GNU/Linux 2.6.32, BuildID[sha1]=2e902433d24ef4167b9d50a763a943a14cdda43f, not stripped`

##### Running the binary

So you have a binary. Now you want to copy it over to your ARM platform and run it. First, make sure the cross compiled libraries you built are on the device, in the location the binary is expecting them to be! You can point your binary in the correct direction by modifying the LD_LIBRARY_PATH variable:

`export LD_LIBRARY_PATH=[path to ARM libs]:{LD_LIBRARY_PATH}`

Your binary may also need the correct executing permissions. Make the binary executable via

`chmod +x [binary name]`

and try executing it via `./[binary name]`. If it works, woo! 

...it may not. I've had to finagle to make this work. If this does not work, we will figure out what your binary needs that it isn't getting. Take a look at the output of 

`objdump -j .interp -s ./[binary name]`

Looks somewhat like this:

```
$ objdump -j .interp -s ./segmentation.arm

./segmentation.arm:     file format elf32-little

Contents of section .interp:
 8154 2f6c6962 2f6c642d 6c696e75 782d6172  [LIBRARY THING]
 8164 6d68662e 736f2e33 00                 mhf.so.3.
```

Speaking from my own experience, `[LIBRARY THING]` was `/lib/ld-linux.so.3`. On the board was `/lib/ld-linux-armhf.so.3`, so this issue was solved by creating a symlink from `-armhf` to the one I needed:

`ln -s /lib/ld-linux-armhf.so.3 /lib/ld-linux.so.3`

Furthermore, certain libraries may be named incorrectly. In this case, make another symlink (example):

`ln -s /usr/lib/arm-linux-gnuhf/libavutil.so.51 /usr/lib/arm-linux/gnuhf/libavutil.so.52`

Your binary should be able to run now!
