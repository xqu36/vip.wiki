# Overall Goal

The final objective of sound processing is to sense when cars are approaching and send a signal to the server. This will be possible by combining FFT and amplitude analysis.

# Progress

### Software

Now, the sensor and python code (2.7.9) are set up to read values and return the Root Mean Square (RMS) for a .125 second time interval. 16 time intervals are recorded (2 sec) and a RMS calculation is performed on each time stamp. These RMS values are then compared to inquire if they are increasing, decreasing or remaining the same. The pattern of these intervals that is of interest is if they are increasing. This indicates that some disturbance is consistently increasing in dB (wether it be a car or some other interference).

### Libraries

- pyaudio
- wave
- numpy
- math

### Hardware

Both of the waterproof mics do not work. Each time they are hooked up to 12V, they short and the manufacturer has discontinued that product. All of the testing done with the current software has been done with the raspberry pi 2 using a "SYBA SD-CM-UAUD USB card" and a non-waterproof microphone. 
The following microphones have been ordered:
- Knowles MR-28406-000
- PUI Audio inc POW-1644L-LWC50

The following amps have been ordered:
- Maxim MAX9814

The mic in the box not is NOT waterproof

# Future code

As of now, the code calculates the average slope of the time stamp's RMS values. Through testing, it needs to be determined what slope is indicative of a car approaching (perhaps it is the case that the speed of the car will affect this). If the slope meets the condition determined through testing, the code needs to perform a FFT on the data. After the FFT, the code then needs to determine if some of the prevalent frequencies correlate with car frequencies (this will also need to be determined through further testing)

# Problems with current code

The problems are well documented with comments throughout the code. The main issues are:

- Saving the WAV files takes a long time and might not be necessary
- The calculation for the RMS value is too process heavy and there might be a simpler way
- Calculating the average slope takes too much processing power for what it does and needs to be replaced with a simpler method

### Instructions to implement code

- As of now, the code is set up to print the RMS value each time one is taken. This needs to be taken out. Instructions are included in the code to fix this.
- The loop should be fixed to be an infinite loop of recording 2 sec time intervals. There are instructions in the code to fix this. It is not infinite now for testing purposes and getting rid of the errors previously mentioned.