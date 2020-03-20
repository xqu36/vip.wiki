## THIS IS A DOCUMENTATION ON HOW TO EXECUTE THE NODE.js FILES
                      (These steps are for Ubuntu 16.04 only)
______________________________________________________________
      Login as superuser by typing the command - `sudo su`
      cd into the location where you will be using the application.

### First, install nodejs
      `sudo apt-get update`
  
      `sudo apt-get install nodejs`
### Next, install npm
      `sudo apt-get install npm`
### To check the version of node you have installed, type the following command
      `node -v`
### Once that is done, we need to install the 'express' module that required to run the application. 
      `npm install -g express` or `npm install express`
### Now we have to install the other modules that are listed in the 'package.json' file. (Look for modules under dependencies) 
      `npm install NAME OF THE MODULE`
      
## Running the Application
###### A basic file would be created - app.js. This is the file you will be executing whenever you want to run the application. The following command will execute the application:

      `node app.js`
      
###### If a new tab is not opened in any of the browsers, open a new tab and type: localhost:8080
