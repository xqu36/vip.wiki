# Techcities Android app

![Welcome Screen](https://github.gatech.edu/llerner3/vip/blob/VIP_Fall2017/mobileApp/Techcities%20Official%20Screenshots/Welcome%20Screen%201.png =100x20)

## How to load project onto Android Studio

Be sure that you have the latest working copy via `git pull`.  
Open up Android Studio and select 'Open an existing Android Studio project.'  
On the popup finder, navigate to vip/mobileApp, select Techcities-java, and click Open.  
It will take a few minutes for Android Studio to load and index all the files.
You will know that everything has been loaded successfully when there is no progress/status message on the bottom bar.  
  
Note: If you are asked to upgrade to Grade 4.0.0, click one of the options to ignore (Remind Me Tomorrow/Ignore for Project). The app is running on Gradle 2.3.3 and has no problems.

## Running the app/Compatible devices

Currently, the app is compatible with the Google Pixel API 25 and the Nexus 7 (2012) API 23.  
The Google Pixel API 25 is the preferred emulator for this app because all constraints are catered towards mobile devices rather than tablets.
Thus, running the app on another phone/emulator may make the objects (buttons/text fields/etc.) seem a little out of place.

You can run the app by clicking the green Play button on the top bar of Android studio.  
A popup will show indicating you to select a Deployment Target AKA an emulator.  
If you don't have an emulator created, click Create New Virtual Device at the bottom.  
Under the Phone Category, select the Pixel and click Next.  
Then select Nougat (API 25) and click Next. The process of creating an emulator will take a few minutes.  
Once the emulator has been setup, you will see Pixel API 25 as a choice for Deployment Targets when you click the Play button.  
Select the Pixel and click OK. It will take a few minutes for the emulator to come online and display the app, especially the first time.  

Note: If you are getting an error along the lines of "Gradle build failed", try the following steps:  
Between each step, ensure that the previous task has fully finished (keep an eye on the bottom bar).  
1. Under the Build tab at the top, click Clean Project
2. Under the Build tab at the top, click Rebuild Project  
3. Under the Build tab at the top, click Build APK  
Now try running the app via the Play button.

## Activities and layouts

## Model

## Images and Drawable

## Custom List View

## Persistence/Future plans