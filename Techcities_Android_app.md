# Techcities Android app [(#278)](https://github.gatech.edu/llerner3/vip/issues/278)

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

## Running into errors

If you're running into errors, select Logcat on the bottom bar of Android Studio. Logcat is a part of Android Studio that logs everything that happens during the lifetime of the app. This means that all errors and exceptions will be logged here.  
Select Logcat and run the app via the Play button. You will see a bunch of garbage messages but focus on the ones that are written when your issue occurs.   
If there is some sort of error, it will be highlighted in red.  
For example, if my app crashes when I navigate to the Register Screen via the Register Button, I will pay attention to Logcat's messages when I tap the Register button. I might see a RuntimeError highlighted in red and I can use that message to get more information on what I did wrong.   

If you still can't figure out what is going on, feel free to highlight the relevant part of the Logcat exception message and look it up on Google. More often than not, you will find a plethora of stackoverflow threads that had the exact same problem.  

As a last effort, you can email me at kpatel370@gatech.edu. Please be sure to try everything from above and ask around before emailing me. It can be very hard to help you through email. I am free to answer all questions related to the app.  

## Activities and layouts  

Here's a quick tour of the app, detailing each activity and what it does.

### Welcome Screen  
<img src="https://github.gatech.edu/llerner3/vip/blob/VIP_Fall2017/mobileApp/Techcities%20Official%20Screenshots/Welcome%20Screen%201.png" width="250">.  
The screen that the user is greeted with when the user opens the app.  
Here, the user is either able to login using relevant user information or navigate to the Registration Screen.  
If the user puts in incorrect information, a non-interactive popup will tell the user that the information was incorrect.  
If the user puts in the correct information and taps the Login button, the user will be taken to the Nodes Screen.  
If the user taps the Register button, the user will be taken to the Register Screen.  
Note: If the user has already filled in the email text field on the Welcome Screen, if the user navigates to the Register Screen via the Register button, the email field will already be filled in.  
  
### Register Screen  
<img src="https://github.gatech.edu/llerner3/vip/blob/VIP_Fall2017/mobileApp/Techcities%20Official%20Screenshots/Register%20Screen.png" width="250">.       
The screen that the user comes to after tapping the Register button on the Welcome Screen.  
Here, the user can either fill in relevant user information and tap Register to successfully register an account or go back to the Welcome Screen.  
The user can go back by tapping the Back (left arrow) button on the top left.  
If the user does not fill in all text fields and taps Register, the user will be alerted with a non-interactive message to fill out all text fields.  
Additionally, if the user does not correctly fill in the two password fields, the user will be notified to do such.  
The email field currently does NOT check to see if the user input a valid email. This is a problem that will be solved with persistence (detailed below).  
If the user fills in all text fields correctly and taps Register, the user will be taken to the Nodes Screen.  
  
### Nodes Screen  
<img src="https://github.gatech.edu/llerner3/vip/blob/VIP_Fall2017/mobileApp/Techcities%20Official%20Screenshots/List%20of%20Nodes.png" width="250">.  
The screen that the user is brought to when the user either taps Login at the Welcome Screen or Register at the Register Screen.  
The Nodes Screen displays a list of all nodes setup in the cities of Atlanta and Decatur. Each element in the list consists of the Node name and a picture describing where the node is located (i.e. Node name = Ponce City Market and a picture showing Ponce City Market).  
The user can either logout or select a node.  
The user can logout by tapping the three dot menu on the top right and tapping Logout. This will take the user to the Welcome Screen.  
The user can select a node by tapping on one of the nodes in the list (can tap anywhere: the text, image, or whitespace).  
  
### Individual Node Screen  
<img src="https://github.gatech.edu/llerner3/vip/blob/VIP_Fall2017/mobileApp/Techcities%20Official%20Screenshots/Ponce%20City%20Market%20Node.png" width="250">.  
The screen that the user is taken to once the user taps on a node.  
This screen is different for all nodes (i.e. descriptions and data are different for each node).  
The individual node screen will give a description of the location of the node and some graphs that show what type of data the node has collected.  
The user can either scroll through the graphs or go back to the Nodes Screen.
The user can go back by tapping the Back button on the top left.  
The user can scroll through the graphs by physically using their finger to scroll down the page.  

## Model

I created a Singleton Model instance to be used by all activities in the app (Read up on singletons at http://www.oodesign.com/singleton-pattern.html).  
The Model class is instantiated and its no-param constructor is called when the app starts up. I use the model throughout all activities via the public getInstance() method.  
The model stores a UserManager object that holds a list of users and an ArrayList that holds Nodes.  
I create a few fake users in setupUsers() so that I don't have to create a user each time I start the app (I use "test" and "test" for user and pass).  
I also create the three Nodes (Ponce City Market, North Ave, and Decatur) via setupNodes() in the Model class.  
Additionally, I grabbed some datapoints from the 40k_datapoints.csv excel file on the vip github.  
I setup the respective sensor arrays (temperature, IR, pressure) in setupData().  

tl;dr I create a single instance of the model that is passed around between classes.

## Images and Drawable  
I used static images that I found online to show each of the node locations. These images are located in res/drawable.  
If you want to add an image to the app, navigate to res/drawable in Explorer/Finder and drop the image in there.  
On Android studio, you can refer to the image via `@drawable/image_name`.  
For more instructions, check out https://stackoverflow.com/questions/29047902/how-to-add-an-image-to-the-drawable-folder-in-android-studio.  

## Custom List View  
I used a custom list view to populate the nodes on the Nodes Screen.  
To do this, I created a layout file called listview_activity.xml under res/layout. Please don't edit the file unless necessary because it will offset the description and images.  
I populate the listview itself in NodesActivity.java using an adapter.  
I created a list that holds hashmaps, one hashmap per node. 
Additionally, I created arrays "from" and "to" to specify what attribute of a node matches up to what element on the activity.  

## Persistence/Future plans

Currently, the app does not have persistence. This means if you created a user in the app, it will NOT be saved if you close and reopen the app.  
The next steps on the roadmap are:  
1. Add persistence for users (most easily done with Firebase Auth)
2. Add persistence for nodes (probably should be done by connecting to a SQL server)
3. Allow users to add snapshots of data for each node
(i.e. A user who is currently at Ponce can add data by taking a "snapshot" which uses the phone's sensors to collect noise, brightness, temperature, etc.)  

Note: You can setup Firebase Auth within Android Studio by selecting Tools then Firebase at the top.