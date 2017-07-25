# Table of Contents

1. [Overview](#overview)   
2. [Getting Started](#getting-started)
    1. [Background Reading on Event Detection](#background-reading-on-event-detection)
3. [Manipulating Audio Data In Python](#manipulating-audio-data-in-python)
    1. [Turning Wav files into Samples](#turning-wav-files-into-samples)
    2. [Breaking Samples into Windows](#breaking-samples-into-windows)
    3. [Peak Frequency Detection](#peak-frequency-detection)
    4. [RMS/dB Analysis](#rms/db-analysis)
    5. [Example Car Detection](#example-car-detection)
4. [Recording and Analyzing Live Data](#recording-and-analyzing-live-data)
5. [Future Audio Analysis](#future-audio-analysis)
6. [Building an Audio Classifier](#building-an-audio-classifier)

# Overview

This wiki page will go over various methods of detecting audio events and links to helpful references. For previous work with the microphone and audio event detection, please refer to the following pages

> https://github.gatech.edu/llerner3/vip/wiki/Train-Detection#microphone - What this page is built from

> https://github.gatech.edu/llerner3/vip/wiki/%5Bv1.0%5D-Microphone - Working with the mic and zedboard

> https://github.gatech.edu/llerner3/vip/wiki/Audio-sensor - Same topic, but can't find the code it references

The primary event that we were concerned about when writing this page was train detection, but with the right detection values any event that generates unique audio can be found.

# Getting Started

You will need to install a recording/analysis program to begin to find the correct parameters for an audio event. I am currently using [Audacity](http://www.audacityteam.org/). The program itself is useful, but it also allows plugins based on the Nyquist language to be used. Two plugins that will be very useful are [Wave Stats](http://forum.audacityteam.org/viewtopic.php?f=39&t=38134&p=99454#p99454) and [ACX Check](http://wiki.audacityteam.org/wiki/Nyquist_Analyze_Plug-ins#ACX_Check). Download these two plugins, and follow the instructions on how to [install](http://wiki.audacityteam.org/wiki/Download_Nyquist_Plug-ins#install) them. After putting them in your plugins folder, go to Effect->Add/Remove Plugin to enable the plugins. The plugins should now be available under Analyze. 

The python code we are using with the microphone records audio in 16 bit mono. You can have audacity record the same or manipulate it later to get it into the correct format. It is useful to be familiar with the [Audacity Shortcuts](http://wiredpen.com/resources/audacity/audacity-keyboard-shortcuts/), especially CTRL-D (Duplicate) as it will allow you to highlight useful parts of a larger file and extract just that part. To move audio from an audacity project to a .wav file for analysis, you need to go to File->Export Audio. 

After you have recorded samples of an event you are trying to detect, you can do some preliminary analysis with the plugins that you just downloaded. Highlight a section of audio and go to Analyze->ACX Check. This will return something similar to this image:

[[images/trainDetection/acx_capture.png]]

This can be helpful when attempting to verify that your python code is returning correct dB and RMS values. 

# Background Reading on Event Detection

Before you proceed to the next sections, you should be somewhat familiar with the content in the following links:

> http://samcarcagno.altervista.org/blog/basic-sound-processing-python/ - Basics of working with audio in python

> https://pdfs.semanticscholar.org/cd34/eaa0029ba9f6cfc4a1ed64722e05a476079f.pdf - What the train detection code is based on

> https://stackoverflow.com/questions/4160175/detect-tap-with-pyaudio-from-live-mic - Related Work

> https://en.wikipedia.org/wiki/Decibel 

Additionally, you can read some of the following for more information:

> http://journals.plos.org/plosone/article?id=10.1371/journal.pone.0144610 - A reference for where future work should head

> http://greenteapress.com/thinkdsp/thinkdsp.pdf - A reference 

> [Listening to Caltrain: Analyzing Train Whistles with Data Science](https://svds.com/listening-caltrain/)

> [Acoustic Event Detection Using Machine Learning: 
Identifying Train Events](http://cs229.stanford.edu/proj2012/McKennaMcLaren-AcousticEventDetectionUsingMachineLearningIdentifyingTrainEvents.pdf)

# Manipulating Audio in Python

### Turning Wav files into Samples

After you have some audio data and have done some preliminary analysis in Audacity, you can move on to more advanced analysis with python. The first step is to convert the wav file into a format you can manipulate.  

```python
from scipy.io import wavfile

def getRecordedFrames(fileName, Channels=1):
    sampFreq, frames = wavfile.read(fileName)
    lenData=float(len(frames))

    # Turn a stereo recording into mono
    if Channels>1:
        frames = frames[:,0]

    ## Uncomment the next line if you want an int16 data to be converted to floating values between -1 and 1
    #frames = frames / (2.0**15)                    #convert it to floating point between -1 and 1

    print('data type: ', frames.dtype)  # int16
    print('shape: ', frames.shape)  # (40000, 1) 40k sample points
    print('duration: ', (lenData / sampFreq))  # gives the duration of the sample
    print('lenData: ', lenData) # Number of samples

    return (frames, sampFreq)
```

### Breaking Samples into Windows

Now you can decide on the size of the frames that you would like to look at. To just get dB values, you might just consider looking at frame sizes of .125 seconds. From the paper linked above, they used a frame size of 5 seconds to detect events. We will be implementing their Volume-based event detection (without overlapping windows) in a series of steps below.

To begin with, we need to break up the audio file into smaller bits.

```python
frames, sampFreq = getRecordedFrames('C:\\Desktop\\6-9-17.wav')
lenData = float(len(frames))                            # Number of Samples
howManyChunks = math.floor((lenData/sampFreq)/5.0)      # (lenData/sampFreq)=Duration of recording. (Duration/WindowSize)=# of windows
whereToBreak = int(lenData/howManyChunks)               # Size of Windows in samples
frames_chunk=[]

longtermAvgVol = getDb(frames)                          # Get the average dB value of the entire recording
longtermAvgRms = getRms(frames)                         # Get the average RMS value of the entire recording

for i in range(int(howManyChunks)):
    frames_chunk = frames[i*whereToBreak:whereToBreak*(i+1)]
```
The above code will segment a wav file into chunks of 5 seconds each. This will now allow us to look at the parameters we care about. In this case, we will be looking at the volume in two different ways: RMS and decibels. 

### Peak Frequency Detection

There are a variety of ways that we can analyze audio data. Another method is to look at the frequency components. In this case we will be analyzing the peak frequency of a window. Some events can be directly associated with a specific frequency or frequency range, such as a whistle blowing. If this frequency is unique in the environment that the node is in, it will be an indicator of the event. To perform this analysis, we use the following function:

```python
from scipy.fftpack import fft, fftfreq

def getPeak(frames, rate=44100):
    # Find the peak in the coefficients
    signalFFT = fft(frames)
    freqs = fftfreq(len(signalFFT))
    idx = np.argmax(np.abs(signalFFT))
    freq = freqs[idx]
    peakFreqInHertz = abs(freq * rate)
    return peakFreqInHertz
```

### RMS/dB Analysis

In the above code sample, when we called getDB and getRms, we are finding the average decibel and RMS values over the entire length of the audio. Note that these are the same quantities expressed in different ways. If we had a 10 minute audio file, this would be the average values over all 10 minutes. The functions to find the decibels and RMS are:

```python
import numpy as np

longtermAvgVol = getDb(frames)                          # Get the average dB value of the entire recording
longtermAvgRms = getRms(frames)                         # Get the average RMS value of the entire recording

def getDb(frames):
    #This returns the RMS in dB
    frames_copy = frames.astype(np.float)
    dat = frames_copy / 32768.0
    magSq = np.sum(dat ** 2.0) / len(dat)
    dB = 10.0 * math.log(magSq,10.0)
    return dB

def getRms(frames):
    #This returns the normalized RMS value
    frames = frames / (2.0 ** 15)  # convert it to floating point between -1 and 1
    return np.sqrt(np.mean(np.square(frames)))
```

Once we have the average values for the entire recording, we can compare these to the values over a much smaller segment of time. To do this, we find the dB and RMS values over a 5 second window. We can then compare these window values to the values over the entire recording. In the case of a train, the idea is that there will be a long time where there is no train, which should have a lower energy/volume level. When a train approaches the node, it will bring a significant increase in volume that will be detected by the microphone. In the for loop we will get the values for the windowed period. If they are much greater (2 times) than the average levels from the entire recording, an event has been detected.

```python
for i in range(int(howManyChunks)):
    frames_chunk = frames[i*whereToBreak:whereToBreak*(i+1)]
    decibel = getDb(frames_chunk)
    rms = getRms(frames_chunk)
        if rms>(2*longtermAvgRms):
        print(' Audio Event Detected ')
```
### Example Car Detection

During the summer of 2017 we went to get audio data from Decatur multiple times. Most of this audio was just ambient noise while waiting for a train. However, due to our proximity to the road, it provided reasonable data for car audio analysis. Here is an overview of a [15 minute segment](https://github.gatech.edu/llerner3/vip/wiki/doc/general_design/trainDocsAndAudio/6-9-17.wav) that we gathered on 6/9/17:

<p>
 <img src = "https://github.gatech.edu/llerner3/vip/wiki/images/trainDetection/6-9-17_overview.jpg">
</p>

Most of the spikes that you see are cars passing by, with there being around 4 events that are marta trains. To check the validity of the audio event detection method we are using, I decided to use a small segment of this data that contained 7 cars to see if it detected them. Here is an overview of this segment. Here is the [audio](https://github.gatech.edu/llerner3/vip/wiki/doc/general_design/trainDocsAndAudio/cars.wav)

<p>
 <img src = "https://github.gatech.edu/llerner3/vip/wiki/images/trainDetection/cars.jpg">
</p>

You can see that there are around 7 dominant peaks. Just eyeballing the data it appears to me that an average car event lasts for around one second. Therefore, I changed the window size of the code to be 1 second and tried different values for the RMS multiplier, with 1.75x detecting 7 audio events. Here is where I heard the audio (circles) vs where the code recognized an event (shaded squares) above the threshold, the graph of the events from the code, and the output of the program:

<p>
 <img src = "https://github.gatech.edu/llerner3/vip/wiki/images/trainDetection/analysis.jpg">
 <img src = "https://github.gatech.edu/llerner3/vip/wiki/images/trainDetection/CarDetection.png">
 <img src = "https://github.gatech.edu/llerner3/vip/wiki/images/trainDetection/outputEvents.jpg">
</p>

This is just a preliminary analysis. Running the same code over a different chunk containing 7 cars only results in 4 cars being detected. Instead of looking just at segments in time, we should apply a window to the data to allow for events that overlap boundaries. It will also require additional tweaking of the parameters. 


# Recording and Analyzing Live Data

The next step is to now get data live from the microphone and perform an analysis on it. In python, this necessitates the use of [pyAudio](https://people.csail.mit.edu/hubert/pyaudio/docs/). The basic template to get data from the microphone is as follows:

```python
import pyaudio

def getAudio():
    CHUNK = 512  # Changing the recording seconds might require a change to this value
    FORMAT = pyaudio.paInt16
    CHANNELS = 1
    RATE = 44100
    RECORD_SECONDS = 5  
    CHUNKS_TO_RECORD = int(RATE / CHUNK * RECORD_SECONDS)

    p = pyaudio.PyAudio()

    stream = p.open(format=FORMAT,
                    channels=CHANNELS,
                    rate=RATE,
                    input=True,
                    frames_per_buffer=CHUNK)

    print("* Recording audio...")

    frames = np.empty((CHUNKS_TO_RECORD * CHUNK), dtype="int16")

    for i in range(0, CHUNKS_TO_RECORD):
        audioString = stream.read(CHUNK)
        frames[i * CHUNK:(i + 1) * CHUNK] = np.fromstring(audioString, dtype="int16")

    print(frames)
    print("* done recording\n")

    print("closing stream")
    stream.stop_stream()
    stream.close()
    p.terminate()
    return frames
```

# Future Audio Analysis 

In the future, using the [pyAudioAnalysis](https://github.com/tyiannak/pyAudioAnalysis) library would be a good choice. It already implements many of the detection features that we are looking into and adds additional capacity. 

Read the [wiki](https://github.com/tyiannak/pyAudioAnalysis/wiki) for the full list of features. 

# Building an Audio Classifier

The next step in audio detection is to build a machine learning classifier that will build a model of a car's audio sample. Here are some resources for this kind of work.

>  