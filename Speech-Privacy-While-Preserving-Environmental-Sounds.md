# Introduction

## Motivation

This page is dedicated to the research and development of speech obfuscation in recorded audio signals that may contain human voice. The goal is to protect the privacy of those being recorded by making speech unintelligible but keeping the intonation of the user and any background sounds. For example, by preserving the prosodic or intonation information of the signal, a listener can determine if someone is distressed or in need of help. Sounds of gunshots, someone yelling, or sirens are preserved and can indicate emergency events. 

## Overview

Extensive research in speech recognition already exists in which signals are filtered to remove background noise and are focused on extracting prosodic information for various applications (i.e. encoding/decoding for telecommunications, voice assistants, voice recognition for security, etc.). We, however, are essentially doing the opposite: “filter out” the speech and keep background/environmental sounds. To do so, the signal first needs to be analyzed for its vocal tract information (sounds produced by the throat, lips, and tongue). A pre-recorded vowel sound is then used to replace the vowels in the identified syllables. The modified signal is synthesized and the result should have unintelligible speech with minimally-distorted environment sounds. 

NOTE: All programming was done in MATLAB and the code has been written out for easier reading.  

## How Can We Model Human Speech?

Human speech production can be modeled by linear source-filter model consisting of the voice source, the vocal tract, and lip radiation.

The voice source is created when our vocal folds (a.k.a. vocal cords) interact with the airflow produced from the lungs. The opening and closing of the vocal folds per second is known as the fundamental period, T, and its inverse, 1/T, is the fundamental frequency we commonly refer to as “pitch.” Voice detectors are used in applications to determine if a region in a signal is voiced or unvoiced and using this information they can apply algorithms to achieve certain effects. Knowing the pitch, an impulse wave generator can be used to estimate the source. 

The vocal tract can be thought of as a filter that air passes through to produce sound. The tongue, teeth, nasal cavities, palate, and lips all interact with one another to create distinct sounds like the vowel /uw/ in “good” or the /s/ consonant in “snake.” 

Processing on speech signals usually occurs on windowed regions of the signal at a time. A common region or frame length L can be anywhere between 10-40ms depending on the sampling frequency Fs. In addition, these frames are overlapped by a length R of L/2 or L/4. Currently, this algorithm uses a frame length of L = 30ms, an overlap of R = 15ms, and a Hamming window equal to that of the frame length. 

```
[input, fs] = audioread('sentence1.wav'); % Read audio file
L = round(30*fs/1000); % 30ms frames
R = round(15*fs/1000); % 15ms frames
n = 1;

while (n+L-1 <= length(input)) % Looping through signal
    x = input(n:n+L-1); % Processing a frame at a time
    xw = x.*hamming(L); % Applies a Hamming window to the frame
    ...
    n = n + R; % Overlapping frames
end
```

# Vocalic Syllable Detector

## Background

In a simple voice detector, if the region contains a pitch that can be produced by the human vocal folds, then it is considered voiced. The human pitch can range from 80-200 Hz for an adult male and 150-350 Hz for an adult female, with children being able to reach up to a pitch of 500 Hz. So, when analyzing a region or frame, if the calculated pitch falls between 80-500 Hz, it can be categorized as voiced. However, there will sometimes be sounds that fall in this range that don’t belong to people speaking. We can also check for the energy of a frame to determine if there are people speaking, as voiced frames of a signal tend to have higher energy content than unvoiced regions. Looking at energy content can also add a third classification: silent regions. 

## Voiced, Unvoiced, or Silent (VUS)?

### Short-Time Energy 
The first step in categorizing a frame is to look at its energy content. Generally, unvoiced segments have lower amplitudes than voiced segments, and silent segments have even lower amplitudes. As such, looking at the short-time energy of the frames can help differentiate between the three categories. A common method for analyzing the short-time energy of a frame is to calculate its RMS (Root-Mean-Square) value. If the RMS value is less than a certain threshold, then the frame is categorized as silent and no processing is done on that frame. 

`energy = rms(x);`

Next is trying to determine if the frame is voiced or unvoiced using a pitch detector. 

### Pitch Detector

There are many pitch detection algorithms for finding the fundamental frequency Fo in a frame. The current pitch detector uses the autocorrelation method to identify the fundamental period between peaks since it is simple yet effective.

First the frame is clipped using a 3-level center clipper. A clipping function eliminates any extraneous peaks produced by the autocorrelation function while preserving the periodicity of the frame. 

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

Next, a modified autocorrelation function is applied to the clipped frame and the max value (the highest peak) is recorded. Since we only care about the pitches within the possible human range (80-500 Hz), the autocorrelated function is taken from pmin = (fs/500) and a pmax = (fs/80).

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

R0 is then calculated, which is the highest peak of the overall autocorrelated frame. 

```
R0 = 0;
for m=1:L
    Ro = Ro + xwClipped(m)*xwClipped(m);
end

% Or alternatively:
% R0 = max(xcorr(xwClipped));
```

Combining all the conditions together, if the short-time energy was less than a threshold, then the frame is categorized as silent. If Rmax is greater than a predetermined threshold (R0 times a voicing ratio -- typically chosen to be between 0.2-0.4), then the frame is labeled as voiced, otherwise it's unvoiced.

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

## Syllable Detector

Apart from the VUS discrimination, its important to determine syllables within a word so that it can be masked with the replacement vowels (the program currently uses two pre-recorded vowels for replacement). For simplicity, here's an example at syllable boundary detection by only looking at voiced and unvoiced/silent regions. 

```
% Outside while loop
syllable = 0; % Boolean - Is the voiced region a syllable?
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

