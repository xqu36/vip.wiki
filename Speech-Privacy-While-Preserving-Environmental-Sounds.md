# Table of Contents

1. [Introduction](#introduction)
    1. [Motivation](#motivation)
    2. [Overview](#overview)
    3. [How Can We Model Human Speech?](#how-can-we-model-human-speech)
2. [Vocalic Syllable Detector](#vocalic-syllable-detector)
    1. [Background](#background)
    2. [Voiced, Unvoiced, or Silence (VUS)?](#voiced-unvoiced-or-silence-vus)
        1. [Short-Time Energy](#short-time-energy)
        2. [Pitch Detector](#pitch-detector)
        3. [VUS Determination](#vus-determination)
    3. [Syllable Detector](#syllable-detector)
3. [Linear Predictive Coding](#linear-predictive-coding)
    1. [LPC Background](#lpc-background)
    2. [Autocorrelated LPC Polynomial Coefficients](#autocorrelated-lpc-polynomial-coefficients)
    3. [Replacing the LPC Coefficients](#replacing-the-lpc-coefficients)
4. [Translating the code to Python and Optimization](#translating-the-code-to-python-and-optimization)
    1. [Translation](#translation)
    2. [Optimization](#optimization)
5. [Conclusion](#conclusion)
    1. [Future Work](#future-work)
6. [References](#references)

# Introduction

## Motivation

This page is dedicated to the research and development of speech obfuscation in recorded audio signals. The goal of the project is to protect the privacy of those being recorded by making the speech unintelligible but keeping the intonation of the user and any background sounds. For example, by preserving the prosodic or intonation information of the signal, a listener can determine if someone is distressed or in need of help. Sounds of gunshots, someone yelling, or sirens are preserved and can indicate emergency events. 

## Overview

Extensive research in speech recognition already exists in which signals are filtered to remove background noise and are focused on extracting prosodic information for various applications (e.g. encoding/decoding for telecommunications, voice assistants, voice recognition for security, etc.). We, however, are doing the opposite: “filter out” the speech and keep the background/environmental sounds. To do so, the signal first needs to be analyzed for its vocal tract information (sounds produced by the throat, lips, and tongue). A pre-recorded vowel sound is then used to replace the vowels in the identified syllables. The modified signal is synthesized and the result should have unintelligible speech with minimally-distorted environment sounds. 

NOTE: All programming was done in MATLAB and the code has been written out for easier reading. Most of the processing happens in the time-domain.  

## How Can We Model Human Speech?

Human speech production can be modeled by a linear source-filter model consisting of the voice source, the vocal tract, and lip radiation.

The voice source is created when our vocal folds (i.e. vocal cords) interact with the airflow produced from the lungs. The opening and closing of the vocal folds per second is known as the fundamental period, T, and its inverse, 1/T, is the fundamental frequency we commonly refer to as “pitch.” Voice detectors are used in applications to determine if a region in a signal is voiced or unvoiced and using this information they can apply algorithms to achieve certain effects. Knowing the pitch period T, an impulse wave generator can be used to estimate the source. The source is important because it carries the prosody information of the speaker, that is, the intonation and pitch of the person talking. Modern research investigates more complex methods to achieve more accurate estimates of the source (e.g. glottis pulse model). As we will see later, the residual signal (derived from the LPC function) is an example source model that will be used. 

The vocal tract can be thought of as a filter our mouth makes where air passes through to produce sound. The tongue, teeth, nasal cavities, palate, and lips all interact with one another to create distinct sounds like the vowel /uw/ in “good” or the /s/ consonant in “snake.” 

Processing on speech signals usually occurs on windowed regions of the signal at a time. A common region or frame length L can be anywhere between 10-40ms depending on the sampling frequency Fs. In addition, these frames are overlapped by a length R of L/2 or L/4. Currently, this algorithm uses a frame length of L = 30ms, an overlap of R = 15ms, and a Hamming window equal to that of the frame length. 

To demonstrate the effects of this program, a sentence has been prerecorded and saved as `sentence1.wav` for processing. Here's the sentence: "Iguanas and alligators are tropical reptiles."

![Sentence1](images/SpeechPrivacy/iguanas_input.png)

And here's MATLAB code that reads in the sound file and parses through it frame by frame:

```
[input, fs] = audioread('sentence1.wav'); % Read audio file
L = round(30*fs/1000); % 30ms frames
R = round(15*fs/1000); % 15ms overlaps
n = 1;

while (n+L-1 <= length(input)) % Looping through signal
    x = input(n:n+L-1); % Processing a frame at a time
    xw = x.*hamming(L); % Applies a Hamming window to the frame
    ...
    n = n + R; % Overlapping frames
end
```

![Hamming-Window](images/SpeechPrivacy/Hamming_diff.png)

# Vocalic Syllable Detector

The first main objective of the algorithm is to detect vocalic syllables in a signal. That is, find the regions of the signal that contain syllables, if any. To do this, we use a voice detector.

## Background

In a simple voice detector, if the region contains a pitch that can be produced by the human vocal folds, then it is considered voiced. The human pitch can range from 80-200 Hz for an adult male and 150-350 Hz for an adult female, with children being able to reach up to a pitch of 500 Hz. So, when analyzing a region or frame, if the calculated pitch falls between 80-500 Hz, it can be categorized as voiced. However, there will sometimes be sounds that fall in this range that don’t belong to people speaking. We can also check for the energy of a frame to determine if there are people speaking, as voiced frames of a signal tend to have higher energy content than unvoiced regions. Looking at energy content can also add a third classification: silent regions. 

## Voiced, Unvoiced, or Silence (VUS)?

Voiced sounds are those produced by the vibration of the vocal chords. These include all the vowels since they are periodic in time. Unvoiced sounds are generated without the vocal chords' vibrations or any other sound that is not a vowel; examples of human-produced unvoiced sounds include fricatives (/f/), plosives (/p/), and nasals (/m/) -- so basically consonants. Unvoiced sounds also include any other sound that may be in the background, like an airplane flying nearby or a police siren wailing. Silence is...well silence. In speech analysis it is usually depicted as White Gaussian Noise with a small amplitude.

### Short-Time Energy 
The first step in categorizing a frame is to look at its energy content. Generally, unvoiced segments have lower amplitudes than voiced segments, and silent segments have even lower amplitudes. As such, looking at the short-time energy of the frames can help differentiate between the three categories. A common method for analyzing the short-time energy of a frame is to calculate its RMS (Root-Mean-Square) value. If the RMS value is less than a certain threshold, then the frame is categorized as silent and no processing is done on that frame. 

`energy = rms(x); % Energy of a frame`

The following plot shows the energy content of `sentence1.wav`:

![Short-Time-Energy](images/SpeechPrivacy/short_time_energy.png)

Next is trying to determine if the frame is voiced or unvoiced using a pitch detector. 

### Pitch Detector

There are many pitch detection algorithms for finding the fundamental frequency Fo in a frame. Our current pitch detector uses the autocorrelation method to identify the fundamental period between peaks since it is simple yet effective.

First the frame is clipped using a 3-level center clipper. A clipping function eliminates any extraneous peaks produced by the autocorrelation function while also preserving the periodicity of the frame. 

```
maxVal = max(xw); % Find the largest value in the frame
CL = 0.3*maxVal; % Set the clipping threshold
xwClipped = xw; % Make a copy of the windowed frame to be clipped

for i=1:L
    if xwClipped(i) >= CL
        xwClipped(i) = 1;
    elseif xwClipped(i) <= -CL
        xwClipped(i) = -1;
    else
        wxClipped(i) = 0;
    end
end
```

![Clipped-Frame](images/SpeechPrivacy/clipped_frame.png)

Next, a modified autocorrelation function is applied to the clipped frame and the max value (the highest peak) is recorded. Since we only care about the pitches within the possible human range (80-500 Hz), the autocorrelated function is taken from `pmin = (fs/500)` and `pmax = (fs/80)`.

```
Rn = zeros(L,1);
for k=pmin:pmax
    for m=1:L-k
        Rn(k) = Rn(k) + xwClipped(m)*xwClipped(m+k);
    end
end
[Rmax, p_idx] = max(Rn);
fo = fs/(pmin+p_idx-1); % Pitch of frame
```    

### VUS Determination

`R0` is then calculated, which is the highest peak of the overall autocorrelated frame. 

```
R0 = 0;
for m=1:L
    Ro = Ro + xwClipped(m)*xwClipped(m);
end

% Or alternatively:
% R0 = max(xcorr(xwClipped));
```

![Autocorrelation](images/SpeechPrivacy/xcorr_diff.png)

Combining all the conditions together, if the short-time energy was less than a threshold, then the frame is categorized as silent. If `Rmax` is greater than a predetermined threshold (`R0` multiplied by a voicing ratio -- typically chosen to be between 0.2-0.4), then the frame is labeled as voiced, otherwise it's unvoiced.

```
if rms(x) > 0.07
    if Rmax > 0.25*R0
        v = 1; % Voiced
    else
        v = 0.5; % Unvoiced
    end
else
    v = 0; % Silent
end
```

Voiced regions of a signal will be processed with an LPC function (shown later) to reduce speech intelligibility. Unvoiced and silence regions will go unprocessed so that any environmental sounds can be preserved. 

## Syllable Detector

Apart from the VUS discrimination, it's important to determine syllables within a word so that it can be masked with the replacement vowels (the algorithm currently uses two pre-recorded vowels for replacement). For simplicity, here's an example of a syllable boundary detector which only looks at voiced and unvoiced/silent regions. 

```
% Outside while loop
syllable = 0; % Boolean - Is the region a syllable?
syllableCount = 0;
vowelSwitch = 0; % 0 for vowel1, 1 for vowel2

...
% Within while loop

% If last frame was unvoiced/silent (syllable = 0) but current frame is declared as voiced:
if v == 1 && syllable == 0
    syllableCount = syllableCount + 1; % Found new syllable
    vowelSwitch = mod(syllableCount,2); % Chooses which replacement vowel to use
    syllable = 1; % Region of signal is a syllable
% Otherwise, if previous region was a syllable but now it's declared as unvoiced/silent:
elseif v == 0 && syllable == 1
    syllable = 0; % Region is no longer a syllable
end
```

After running the VUS Discriminator, we achieve the following plot!

![Sentence1-VUS](images/SpeechPrivacy/iguanas_input_voiced.png)

The red plot shows the voiced and unvoiced sections of the signal. The higher amplitude regions of the signal are where the vowels are located. The unvoiced letters (i.e. the numerous 's' and the 'p' in 'reptiles') have a naturally lower amplitude. 

# Linear Predictive Coding

## LPC Background 

Linear predictive coding (LPC) algorithms are a popular choice in speech recognition applications for analysis and synthesis because it can closely estimate the vocal tract of a frame. Remember that the vocal tract is essentially a filter our mouth, tongue, lips, and teeth create to produce different distinct sounds. LPC functions attempt to estimate the filter by finding the resonances or formants in a signal. They predict the next point as a linear combination of previous values. Formants can be transcribed as poles in digital signal processing that make up the vocal tract filter.

During the analysis step, the LPC function returns a set of polynomial coefficients that predicts the characteristic of the signal. Using these coefficients, we can model the vocal tract as a transfer function (an all zero-filter) and apply it to the signal to derive a residual signal. During the synthesis step, we can use the LPC coefficients and the residual signal to recreate the original signal through an all-pole filter. 

Fun fact! LPC is commonly used by phone companies for voice compression. Since LPCs linearly estimate the vocal tract, it reduces the redundancy in a signal, making it a great candidate to encode/decode signals on either end of a transmission. 

## Autocorrelated LPC Polynomial Coefficients

The LPC coefficients can either be calculated through the autocorrelation method or covariance method. The coefficients can also be represented as log area ratios (LAR), line spectral pairs (LSP), and reflection coefficients, which are all more stable than the polynomial coefficients. At the time of writing, the autocorrelation method with the basic polynomial coefficients was the chosen method to be researched. Further research can be done to investigate the other advanced representations of the LPC coefficients. 

Anyhoo, MATLAB is super nice and already has an LPC function that uses the autocorrelation method and returns the polynomial coefficients. Additionally, it returns the gain G of the frame. It is called using the following function:

`[a,g] = lpc(xw, order);`

where `a` is an array holding the coefficients, `g` is the gain, `xw` is the windowed frame (not the clipped!), and `order` is the order of the polynomial. Generally the order should be the sampling frequency plus two or four. So, for instance, if `Fs = 16kHz`, then `order = 20`. The order needs to be large enough to account for all the formants in the frame, but small enough to not overestimate and include harmonic frequencies. 

With the coefficients in hand, the residual signal can be calculated by first solving for the predicted signal using an all-zero filter and then subtracting the predicted signal from the original. 

```
% Signal Analysis
xp = filter([0 a(2:end)],1,xw); % Transfer function with all zeros
en = xw - xp; % Residual signal
```

![Original-Predicted-Residual](images/SpeechPrivacy/original_predicted_residual.png)

The residual signal is the source model for the frame. Remember that speech = voice source + vocal tract + lip radiation. The LPC function can derive both the vocal tract and voice source, hence its beauty. To get back to the original signal, apply an all-pole filter to the residual signal with the coefficients:

`sout = filter(g,a,en); % Signal Synthesis`


## Replacing the LPC Coefficients

This is where the meat of this project is: replacing the calculated coefficients with those of the coefficients of some prerecorded vowels. Since we've said that the coefficients represent the resonances of the vocal tract, if we replace them with the coefficients of, let's say, an /uw/ signal, then the synthesized signal will take on the shape of an /uw/ sound. The source, if we recall, carries the intonation of the speaker's voice. Synthesizing the residual signal (the source) with the replacement coefficients (vocal tract) produces a signal that makes speech unintelligible but preserves the prosodic information. Thus we won't be able to understand the conversation a person may be having, but we will still be able to listen to cues in their voice to hear if he/she is in distress and in need of help.

The replacement coefficients are calculated and stored in a matrix, performed before the main loop that parses through the signal. The following is an example of extracting the LPC coefficients for a prerecorded /uw/ sound:

```
[vowel1, fs2] = audioread('uw.wav'); % Read in replacement vowel /uw/

vowelFrames = floor(length(vowel1)/L); % Calculate how many frames there are in the replacement vowel
vowel1LPCs = zeros(vowelFrames, order+1); % Create an empty matrix 
for i=1:vowelFrames-1
    vowel1frame = vowel1(i*L+1:i*L+L).*hamming(L); % Parse through the replacement vowel array
    a_vowel1 = lpc(vowel1frame, order); % Calculate LPC coefficients for replacement vowel
    vowel1LPCs(i,:) = a_vowel1; % Store the LPC coefficients 
end
```

Here's a frequency response graph of the LPC coefficients for the vowel /uw/:

![Freqz-UW](images/SpeechPrivacy/freqz_uw_lpc.png)

The peak values of the plot represent the resonances or formants of the vocal tract. They represent the phonemes of the signal, so we aim to extract these from the /uw/ signal and use them to mask the original signal.

Going back to our LPC synthesis, we can produce the obfuscated signal with the following:

`sout = filter(g, vowel1LPCs(1,:), en);`

Notice how we keep the original signal's gain and source when applying the transfer function. This keeps the prosody of the speaker but makes the actual speech unintelligible since the formants of the /uw/ sound are being used. 

The following shows the end result after `sentence1.wav` has been analyzed and synthesized with the LPC coefficients of an /uw/ signal.

![Result-with-UW](images/SpeechPrivacy/original_result_uw.png)

To create more ambiguity in the resulting signal and thus make it harder to decipher what someone is saying, two different prerecorded vowels were used as replacements for the detected syllables. Using just the vowel /uw/ was not enough to reduce intelligibility. After testing the combination of five different vowel sounds (the five Spanish vowel sounds), it was concluded that /uw/ and /eh/ sounds created the best masking. 

Observe the spectrograms for each vowel sound:

![Spec-UW](images/SpeechPrivacy/spectrogram_uw.png)
![Spec-EH](images/SpeechPrivacy/spectrogram_eh.png)

The following shows the spectrogram for `sentence1.wav` after it has had its LPC coefficients replaced with those of `uw.wav` and `eh.wav`:

![Spec-All](images/SpeechPrivacy/spectrograms_all.png)

The first (top) spectrogram shows the original sentence. The second (mid) spectrogram is the result of replacing the LPC coefficients with only the /uw/ LPCs. The original vowels in the sentence took the shape of the /uw/ vowel (look at the UW spectrogram). Notice how the unvoiced regions are generally untouched. The last (bottom) spectrogram is after the signal has been analyzed and synthesized with the LPC coefficients of sounds /uw/ and /eh/. The graph shows a more "confused" spectral frequency content.  

# Translating the code to Python and Optimization

## Translation

To get this algorithm running on our embedded platform, we needed to translate the code to a different language, as well as optimize the program bottlenecks to get the run time down. Python was chosen, as the numpy library has many similarities with Matlab and would involve a simpler translation process, so the script was manually translated.

Translation of a program from Matlab to Python should be a simple exercise in theory, however presented many unexpected challenges. Automated translation programs were investigated, but most are for Python2 or no longer maintained. None of the programs tested satisfied the constraints of this project. 

To start on this process, we needed to setup a similar environment to that of Matlab. For this we chose to use [spyder](https://pypi.python.org/pypi/spyder). The interface, as seen below, is very similar to that of Matlab and the program provides some additional useful features via [ipython magic](http://ipython.readthedocs.io/en/stable/interactive/magics.html).

![spyder](images/SpeechPrivacy/spyder.png)

There are a couple of differences between Python and Matlab that will need to be kept in mind. 

| Action | Python | Matlab |
|-----------------|--------|--------|
|Array Access      | Starts from 0            | Starts from 1     |
|Slice operations  | Are views into the array | Are copied arrays |
|Basic Data Element| A vector array           | Linear Algebra Matrix |
|Element-wise Operations | Default for Numpy  | Requires .*       |

To get operations to perform in similar fashions from Numpy to Matlab, we will need to specify that the axis to perform operations on is =0. For example:

```python
 maxVal = np.amax(xw, axis=0)
```
For translation of built in Matlab functions to Python, there are several helpful guides [here](http://mathesaurus.sourceforge.net/matlab-python-xref.pdf) and [here](https://docs.scipy.org/doc/numpy-dev/user/numpy-for-matlab-users.html).

However, the main issue is the fact that Matlab has a built in LPC function, whereas Python does not. There are several libraries that have lpc functions, such as [this](https://pypi.python.org/pypi/audiolazy/0.04) and [this](https://github.com/cournape/talkbox), but the former has a unique setup and the latter is only for python2. To work around this, we used only the python implementations of the levinson and lpc functions from the second link and fixed any python2 to python3 issues in the code. However, this is a bit of a hack as we are calling the levinson function only to get the gain of the frame and the lpc_ref does not use this method unlike the Matlab function. There is potential to speed up the process if these issues are fixed in the future. For the latest code, please check the Speech Privacy folder in the code.

## Optimization

Some of the ipython magic features that we are interested in are %prun and %timeit. You can also use cProfile to check your script, but it was not as simple as the ipython magic commands. Here is an example of using these commands in the spyder ipython notebook:

```python
#%prun -l <# lines to show> <function>
%prun -l 25 obfuscate('sentence1.wav', 0)

%timeit for x in range(10000): funcToTest(x)
``` 
Using prun will let us know what functions in our script are running the slowest, for example when we ran it on the original obfuscation script, it returned this output:

![unoptimized-output](images/SpeechPrivacy/unoptimized.png)

Looking at this, it is clear that the only things we should be working to optimize is the VUS function as it spent 190 out of 192 seconds in this function. There is a command to go line by line in the function to find the bottlenecks, however it was not needed in this case as the slow areas were apparent. This is where the %timeit feature becomes useful. For example, we can see the difference between the following two functions.

![functions](images/SpeechPrivacy/exTimeit.png)
![functions-output](images/SpeechPrivacy/faster.png)

Repeating this process in all of the bottlenecks significantly reduced the speed of the program to where the largest delay is in the library that we are using. 

![improved-replace](images/SpeechPrivacy/improvedReplace.png) 

# Conclusion 

The purpose of this project was to reduce speech intelligibility of a recorded signal in an automatic way. The algorithm uses a pitch detector and VUS discriminator to determine if the signal contains speech. By using the LPC coefficients of some prerecorded vowels, the recorded signal can be masked while preserving the intonation of the speaker. 

The code has been placed onto our train detection platform to ensure real time privacy protection for users, but needs to be tested thoroughly to ensure it functions as intended. 

## Future Work
The algorithm works only in cases where one person, maybe two people, is talking. The reason for that is the current pitch detector (autocorrelation method) is not suitable for detecting multiple pitches. If a more advanced pitch detector was used, then perhaps the LPC coefficients could be replaced for _each_ person that was recorded talking. However, preliminary tests of the program show that it can mask some vowels when there are two people talking. 

Although we have gotten the function to run significantly faster and it currently operates on the train detection code, there are still more optimizations that could be performed. The LPC/Levinson functions could be called from their C code implementations, we could take out more redundant function calls, and most importantly pre compute more vowels than the two we have for obfuscation. One main issue that needs to be addressed, is that the system over identifies sections to replace, even during recordings of just noise

# References

https://www.fxpal.com/publications/audio-privacy-reducing-speech-intelligibility-while-preserving-environmental-sounds.pdf
http://eecs.oregonstate.edu/education/docs/ece352/CompleteManual.pdf
http://www.utdallas.edu/~assmann/hcs7367/lab4.pdf
http://web.uvic.ca/~tyoon/resource/auditorytoolbox/auditorytoolbox/proclpc.html
http://my.fit.edu/~vkepuska/ece5525/Projects/Fall2010/Mohamed%20M.%20Eljhani/LPC%20Methods%20Final%20Report.doc
http://home.agh.edu.pl/~turcza/telco/gsm6.10/lpc.pdf
https://github.com/krylenko/LPCsynthesis
(http://www.ece.ucsb.edu/Faculty/Rabiner/ece259/Reprints/110_autocorrelation%20pitch.pdf)
http://www.ece.ucsb.edu/Faculty/Rabiner/ece259/digital%20speech%20processing%20course/lectures_new/Lecture%2013_winter_2012_6tp.pdf
http://www.seas.ucla.edu/~ingrid/ee213a/speech/vlad_present.pdf
https://www.mathworks.com/help/dsp/examples/lpc-analysis-and-synthesis-of-speech.html
http://kom.aau.dk/group/04gr742/pdf/pitch_worksheet.pdf
https://www.ee.columbia.edu/~dpwe/e4896/lectures/E4896-L06.pdf
http://sail.usc.edu/~lgoldste/Ling582old/Week%2010/auto.pdf
http://www.phonetics.ucla.edu/voiceproject/Publications/shue_dissertation.pdf
http://research.cs.tamu.edu/prism/lectures/sp/l8.pdf
http://www.cs.columbia.edu/speech/PaperFiles/2016/levitan_prosody16.pdf