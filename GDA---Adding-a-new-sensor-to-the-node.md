This guide walks you through the process of adding a new sensor to an existing box.  The steps that follow take you from initial sensor testing to writing scripts that send data to the server. Included are the code and results from testing and integrating the MB7363 ultrasonic sensor, Sharp 47 2Y0A710 infrared, and "microphone". 

## Table of Contents ##

1. [Testing Sensors](https://github.gatech.edu/llerner3/vip/wiki/GDA:-Adding-a-new-sensor-to-the-node#testing-sensors)
2. [Hardware Considerations](https://github.gatech.edu/llerner3/vip/wiki/GDA:-Adding-a-new-sensor-to-the-node#hardware-considerations)
3. [Writing python scripts](https://github.gatech.edu/llerner3/vip/wiki/GDA:-Adding-a-new-sensor-to-the-node#writing-python-scripts)
4. [Adding json](https://github.gatech.edu/llerner3/vip/wiki/GDA:-Adding-a-new-sensor-to-the-node#adding-json)
5. [Future Work](https://github.gatech.edu/llerner3/vip/wiki/GDA:-Adding-a-new-sensor-to-the-node#future-work)
5. [FAQ](https://github.gatech.edu/llerner3/vip/wiki/GDA:-Adding-a-new-sensor-to-the-node#faq)

## Testing Sensors ##

TO USE THE R-PI, the guide for setting up and testing the sensor can be found [here](getting_started_testing_sensors).

Otherwise, the arduino uno is a microcontroller that allows fast prototyping for field-testing sensors. Click [here](https://www.arduino.cc/en/Main/Software) to download the arduino software. To wire the sensor correctly to the arduino, follow the [pinout](http://www.webondevices.com/wp-content/uploads/2015/06/callouts.jpg) diagram for reference. 

We used arduinos for initial field-testing due to its straightforward IDE that allows rapid prototyping. A drawback is that the scripts used on zedboard are written in python, so you would need to translate any scripts you found useful on the arduino into python. 

## Hardware considerations ##

Depending on the sensor, you may need to construct additional hardware. For the initial release, the ultrasonic and infrared sensors work optimally when sensing around waist stomach/waist level.  As a result, an auxiliary box was constructed to house the ultrasonic and infrared sensor. the auxiliary box will be connected to the main box via ethernet.  

The box design was laser cutted from a sheet of acrylic. The box faces interlock so that in order to drill additional holes each face can simply be removed. You can file the DXF file [here] (doc/general_design/vip_sensor_box.dxf)

<img src="https://github.gatech.edu/storage/user/8153/files/858618f6-07c8-11e6-9f6c-ff0168889321" width="400">


The disassembled box after being laser cut. 

A 1" diameter hole was drilled using a hole bit. If possible, use a laser cutter instead to avoid cracking the acrylic. If drilling, be sure to drill a couple of smaller holes first to also prevent cracking.

<img src="https://github.gatech.edu/storage/user/8153/files/854b98ca-07c8-11e6-846f-9030639e8560" width="400">

The 1" drilled to the front face.

The adhesive side of a breadboard was attached to the face opposite the hole in order to make wiring neater. For future release solder the wires for a more secure connection. Another advantage for the puzzle piece construction is the relative ease of attaching the components.  This is of course prior to adhering the pieces together. 

Here is the partially complete auxiliary box.  All that is left is to drill a hole a the top for the ethernet connection and to adhere the pieces together.  

<img src="https://github.gatech.edu/storage/user/8153/files/e4301246-07cb-11e6-9352-ba97675bbf60" width="400">

## Writing python scripts ##

How you choose to filter data depends on the type of sensor as well as the data that the sensor sends.  For the initial release, a simple moving average was implemented to reduce noise from the ultrasonic and infrared sensors. Python scripts were used because the raspberry pi runs python out of the box. While many of the libraries are standard, the raspberry pi may not come installed with them. The ones used for the initial release were: 

- os
- subprocess
- time
- datetime
- python-numpy
- csv
- json
- Adafruit_ADS1x15 (for the ADC)
- Adafruit_I2C (Also for the ADC)
- pyaudio
- wave
- math


Most libraries can be installed via the commands: 

     sudo apt-get update
     sudo apt-get install name_of_library 
OR certain python libraries need to be installed with pip
     sudo apt-get pip     (should already be on the board)
     pip install name_of_library
OR there are certain libraries, like some Adafruit libraries, that can't be found with apt-get or pip. For these, 

- scp the entire library folder into the directory that the script that makes use of this library is residing in with:

     `scp path_to_file_or_folder path_to_destination_of_file_or_folder`

- verify that the library folder has an `__init__.py` file. If it doesn't, this can cause some issues when running your script. Create the file with:

     `cd library_Folder`
    
    `touch __init__.py`

To remove a library run the command: 

     sudo apt-get remove name_of_library

and to completely remove:

     sudo apt-get remove name_of_library --purge

Once you have written your python script, ```ssh``` onto the r-pi "username: pi, password: reconfig". And scp the .py file from your computer to the r-pi. To run the python script from the r-pi, run from the r-pi terminal the command: 

     python name_of_file.py

If you want to run the script on the Zedboard, follow the General Design instructions [here] (https://github.gatech.edu/llerner3/vip/wiki/General-Design-Setup-Instructions) to begin communicating with the board. The username and login is 'ubuntu' and 'root'. Once you are in the file system, scp the .py file onto the board. If you included any new libraries, read above for how to add libraries in the terminal. To run the python script from the zed-board, run from the zedboard terminal the command: 

     sudo python name_of_file.py
Sudo is necessary for the script to have access to the I2C bus.

## Adding json ##
  
The easiest way to to create a JSON file is to convert it from a csv file. However, we don't want to keep too much data on the board, so we will be using StringIO instead of creating an actual csv file.

The modules you'd need for this are:

    import csv
    import json
    import time
    try:
        from cStringIO import StringIO
    except:
        from StringIO import StringIO

We are recording time in using the unix epoch standard. This is the number of seconds from 1/1/1970. To call the timestamp, you use:

    var_name = time.time()

The current system we are using to name the JSON is the initial timestamp. Calling time.time() saves the timestame as a float so we need it to cast it as an integer then a string.

    json_name = str(int(time.time())) + ".json"

Since we are using temporary files, we are storing the csv-formatted data into a StringIO. We define the fields for the json in a list variable first. We initialize these as:

    fields = ["timestamp","valid","sensor","data1"]
    strio = StringIO()

The fields represent the order and type of information that we will put in. Be mindful that in order to write to a StringIO, it has to be a string. We write the information by calling:

    strio.write(str(time.time()) + "<# of data points>,<sensor>,%s" % <values received from sensor> + "/r/n")

Once you have gathered enough data values, you can will create another StringIO and dump it into the json. You can call:

    output = StringIO(strio.getvalue())
    data = json.dumps(list(csv.DictReader(output,fields)))
    jsonf = open(json_name, 'w')
    jsonf.write(data)

and close out everything:

    jsonf.close()
    output.close()
    strio.close()

All of this is written in one line. If you want to format it for human reading, change the indentation by instead calling:

    data = json.dumps(list(csv.DictReader(output,fields)), indent=4)

## Future Work ##

- Add the mic to master script
- remove terminal interaction from script once debugging is done
- begin work on pre-processing in vivado
- enable XADC on FPGA

## FAQ ##
- If your code is crashing, like in the following image:
[[images/general_design/errors/problem reading sensor on bus.png]]

add the following lines of code somewhere in your program:

    try: 
    insert code that is crashing here
    except Exception as e:
        print "Error type:{0} message:{1}".format(type(e), e)

This helps with some quick debugging.

- If the terminal looks weird after you type in a particularly long command (such as scp) as in this picture:

[[images/general_design/errors/terminal_weirdness.png]]

Just click enter a few times and keep typing. THis isn't actually a problem.

- If a file is in the directory when you run ls but not recognized when you run your script:

[[images/general_design/errors/madeleyne_I CAN SEE YOU.png]]

In this image Adafruit_I2C.py is the problem. Note how it appears bolded after the ls command is run. To fix this, scp a fresh copy of the file into the directory. 