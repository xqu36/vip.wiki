This is a guide for the installation of OpenCV 3.2.0 onto a raspberry pi 3 for python3. The download and installation process will require a few hours. I have assumed that you have downloaded and installed Raspbian and the RPI is running and functioning perfectly.

For future improvement and ease of install, a build script should be written. 

## Step 1
Update Raspberry PI with newest software
```bash
$ sudo apt-get update
$ sudo apt-get upgrade
$ sudo reboot now
```

## Step 2
```bash
$ sudo apt-get install build-essential cmake pkg-config
```
## Step 3
```bash
$ sudo apt-get install libjpeg-dev libtiff5-dev libjasper-dev libpng12-dev
```
## Step 4
```bash
$ sudo apt-get install libgtk2.0-dev libgstreamer0.10-0-dbg libgstreamer0.10-0 libgstreamer0.10-dev libv4l-0 libv4l-dev
```
## Step 5
```bash
$ sudo apt-get install libavcodec-dev libavformat-dev libswscale-dev libv4l-dev
$ sudo apt-get install libxvidcore-dev libx264-dev
```
## Step 6
```bash
$ sudo apt-get install libatlas-base-dev gfortran
$ sudo apt-get install python-numpy python-scipy python-matplotlib
$ sudo apt-get install default-jdk ant
$ sudo apt-get install libgtkglext1-dev
$ sudo apt-get install v4l-utils
```
## Step 7
Install pip for python 3
```bash
$ sudo apt-get install python3-pip
```
## Step 8
```bash
$ sudo pip3 install numpy
```
## Step 9
Download OpenCV 3.2.0 and Unpack it
```bash
$ cd ~
$ wget -O opencv.zip https://github.com/Itseez/opencv/archive/3.2.0.zip
$ unzip opencv.zip
```
## Step 10
```bash
$ cd ~/opencv-3.2.0/
$ mkdir build
$ cd build
$ cmake -D CMAKE_BUILD_TYPE=RELEASE \
        -D CMAKE_INSTALL_PREFIX=/usr/local \
	-D INSTALL_C_EXAMPLES=OFF \
	-D INSTALL_PYTHON_EXAMPLES=ON \
	-D OPENCV_EXTRA_MODULES_PATH=~/opencv_contrib-3.2.0/modules \
	-D BUILD_EXAMPLES=ON \
	-D ENABLE_NEON=ON ..
```
## Step 11
This process will take 3-4 hours based off number of cores used.
```bash
$ sudo make -j4 (I prefer -j4, because it doesn't use all the cores so it keeps the RasPi cool enough)
# If any errors occurs and the process fails to continue, execute
$ sudo make clean
# Sometimes using multicores can cause problems, so if you face any problems just execute $ sudo make , but keep in mind that it will take much longer so be patient as much as you can and grab your cup of tea.
```
## Step 12
```bash
$ sudo make install
$ sudo ldconfig
```
## Step 13
```bash
$ sudo nano /etc/ld.so.conf.d/opencv.conf
```
opencv.conf will be blank, add the following line, then save and exit nano:
```
/usr/local/lib          # enter this in opencv.conf, NOT at the command line
			(leave a blank line at the end of opencv.conf)
```
save opencv.conf by pressing ctrl+o get back again to the command line by pressing ctrl+x
```bash
$ sudo ldconfig
```
```bash
$ sudo nano /etc/bash.bashrc
```
add the following lines at the bottom of bash.bashrc
```
PKG_CONFIG_PATH=$PKG_CONFIG_PATH:/usr/local/lib/pkgconfig       
export PKG_CONFIG_PATH
```
(leave a blank line at the end of bash.bashrc) save bash.bashrc changes (ctrl+o), then back at the command line (ctrl+x)
## Step 14
Reboot Raspberry PI
```bash
$ sudo reboot now
```
## Step 15
Verify Install by Opening and Python3 and Checking for opencv
```python
$ python3
>>> import cv2
>>> cv2.__version__
'3.2.0'
```

## Conclusion
If all this works, you should be able to load opencv onto python3.