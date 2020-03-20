# Web Based GUI
![](https://github.gatech.edu/storage/user/3541/files/db3282e8-43c7-11e8-879a-8bd7439f97ed)
## Background
The purpose of this GUI is to allow users to control the brewery process by selecting which routines to run and potentially be able to set values for parameters for routines as well as have complete manual  control over each part of the brewery system. This wiki page describes the GUI, its implementations, uses, and future work.

## Implementation
This GUI is entirely web based. The frontend of the GUI is build using HTML, CSS, JavaScript and Bootstrap was used to add better UX design. The backend is built using the Flask framework for Python. 

### The Code Structure for the Flask app:

**Gui.py**<br>
**static/**<br>
**templates/**<br>
Gui.py  - This file has all the Flask server code that handles GET requests from the Frontend as well as interacts with the routines being run on the board. Currently the server is running simulations of different routines for the proper GUI functioning.<br>
static/ - This directory contains all the Javascript, CSS and other static files such as diagram.png. <br>
templates/ - This directory contains all the html pages that are rendered by the Flask server.<br>
## The Frontend
Our frontend implementation was mostly done using javascript, HTML/CSS, and Bootstrap. Initially, the plan was to use reactjs as our library for the frontend, but such seemed unnecessary as the project progressed. With such, the basic UI set up by the frontend allows the user input to be communicated to the backend, and also allows information recieved from the backend to be displayed to the user. In our case, we have a dropdown that allows the user to tell the backend which routine to run, which in turn returns back relevant real-time information, such as current status of routine, flow rate, and temperature as JSON files to be parsed and finally be shown to the user in appropriate places.
## The Backend
The Backend server's main role is to render the frontend page as well as act as the control layer between the routine services running on the pync board and the user controls from the frontend.<br>
Until the routines are completely functional, the server is implemented to simulate different routines step by step. Each routine has a list of major steps that needed to be completed. The simulation starts when the user selects a particular routine and then after every 5 seconds of running, it updates the status of the routine to the next step in the list of steps for each routine. The simulation ends when all the steps of that routine are 'completed'. 
The Control Everything Routine provides manual override access to the user so that they can interact with each part of the brewery process. Thus this routine could not be automatically simulated unless the code for the actual routines running on the board and sensor update code is functional and integrated in the server.
## Setup
The GUI has a very simple setup. The only requirement for the GUI code is Flask.<br>
**Step 1 :** Install Flask for python using _pip install flask_<br>
**Step 2 :** Run the GUI.py using _python GUI.py_<br>
**Step 3 :** Open the browser and navigate to http://127.0.0.1:5000/ or localhost:5000/ (default flask server port is 5000) <br>
## Usage
The Users can select which routine they want to run from the dropdown at the top-right corner.The temperature and fill sensor data for each of the 3 main containers is updated each second(currently using randomly generated data):<br>
![diagram 1](https://github.gatech.edu/storage/user/3541/files/db4c6776-43c7-11e8-9555-e8840a4a464e) <br><br>
Once a routine is selected, the diagram updates the specific parts which are going to be used in the routine with green color. And the current status of the routine, along with elapsed time, is displayed directly below the diagram:<br>
![diagram 2](https://github.gatech.edu/storage/user/3541/files/db3fe8a2-43c7-11e8-8800-d2de1e5479f1)<br>
## Future Work and Potential Additions
**1)** Integrate the actual sensor data and the actual routine progress once they are functional. <br>
**2)** Replace the static diagram image with individual symbols and buttons for each of the parts to provide more interactivity to the users and allow them to change individual values (temperature value for G1, G2 for egs.). Also allow users to manually override each part of this process by using the Control Everything Routine.<br>
**3)** Instead of using static diagram for displaying the parts used in a routine. Dynamically change the color of each of the individual symbols to red, green, yellow or grey depending on their status. (Green-Completed; Yellow-In Progress; Red-To be Completed; Grey-Not part of this routine)<br>



