# Techcities Android app

<img src="https://github.gatech.edu/llerner3/vip/blob/VIP_Fall2017/mobileApp/Techcities%20Official%20Screenshots/Welcome%20Screen%201.png" width="250">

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

### Welcome Screen  
<img src="https://github.gatech.edu/llerner3/vip/blob/VIP_Fall2017/mobileApp/Techcities%20Official%20Screenshots/Welcome%20Screen%201.png" width="250">  
The screen that the user is greeted with when the user opens the app.  
Here, the user is either able to login using relevant user information or navigate to the Registration Screen.  
If the user puts in incorrect information, a non-interactive popup will tell the user that the information was incorrect.  
If the user puts in the correct information and taps the Login button, the user will be taken to the Nodes Screen.  
If the user taps the Register button, the user will be taken to the Register Screen.  
Note: If the user has already filled in the email text field on the Welcome Screen, if the user navigates to the Register Screen via the Register button, the email field will already be filled in.  

### Register Screen  
<img src="https://github.gatech.edu/llerner3/vip/blob/VIP_Fall2017/mobileApp/Techcities%20Official%20Screenshots/Register%20Screen.png" width="250">  
The screen that the user comes to after tapping the Register button on the Welcome Screen.  
Here, the user can either fill in relevant user information and tap Register to successfully register an account or go back to the Welcome Screen.  
The user can go back by tapping the Back (<-) button on the top left.  
If the user does not fill in all text fields and taps Register, the user will be alerted with a non-interactive message to fill out all text fields.  
Additionally, if the user does not correctly fill in the two password fields, the user will be notified to do such.  
The email field currently does NOT check to see if the user input a valid email. This is a problem that will be solved with persistence (detailed below).  
If the user fills in all text fields correctly and taps Register, the user will be taken to the Nodes Screen.  

### Nodes Screen  
<img src="https://github.gatech.edu/llerner3/vip/blob/VIP_Fall2017/mobileApp/Techcities%20Official%20Screenshots/List%20of%20Nodes.png" width="250">  
The screen that the user is brought to when the user either taps Login at the Welcome Screen or Register at the Register Screen.  
The Nodes Screen displays a list of all nodes setup in the cities of Atlanta and Decatur. Each element in the list consists of the Node name and a picture describing where the node is located (i.e. Node name = Ponce City Market and a picture showing Ponce City Market).  
The user can either logout or select a node.  
The user can logout by tapping the three dot menu on the top right and tapping Logout. This will take the user to the Welcome Screen.  
The user can select a node by tapping on one of the nodes in the list (can tap anywhere: the text, image, or whitespace).  

### Individual Node Screen  
<img src="https://github.gatech.edu/llerner3/vip/blob/VIP_Fall2017/mobileApp/Techcities%20Official%20Screenshots/Ponce%20City%20Market%20Node.png" width="250">  
The screen that the user is taken to once the user taps on a node.  
This screen is different for all nodes (i.e. descriptions and data are different for each node).  
The individual node screen will give a description of the location of the node and some graphs that show what type of data the node has collected.  

## Model

## Images and Drawable

## Custom List View

## Persistence/Future plans