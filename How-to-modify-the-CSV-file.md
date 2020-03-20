# How to modify the given CSV file? 
 
* ### Go to [https://github.gatech.edu/llerner3/vip/tree/VIP_Fall2017](https://github.gatech.edu/llerner3/vip/tree/VIP_Fall2017). 

* ### Navigate to server -> dash_board -> expressproject -> PythonScript.
      Download 40k_export_with_id.csv, DateConvert_new.py, Improved_Database.py, and sql_convert.py on your machine.

* ### Make sure you have python version 3.5 or higher. If not, go to [https://www.python.org/downloads/](https://www.python.org/downloads/) and download one.

* ### After you have all required files, run DateConvert_new.py in python, and you will get a csv file named modified_1.csv
  Make sure that the file name in the DateConvert_new.py code matches the CSV file name you are trying to edit.
  DateConvert_new.py is a python script which change timestamp to "MM-DD-YY Hour-Mins-Secs"

* ### Run Improved_Datebase.py in python, and you will get a csv file named modified_2.csv
  Again make sure that the file name in the Improved_Database.py code matches the file name you are trying to edit.
  Improved_Datebase.py is a python script which get rid of all empty columns in csv file.

* ### Run sql_convert.py in python, and you will get a csv file named modified_3.csv
  Again make sure that the file name in the sql_convert.py code matches the file name you are trying to edit.
  sql_convert.py is a python script which add columns location and flag.
* **Location** is a new parameter that shows the name of the location from where the sensor data was recorded.
* **Flag** is a new parameter that shows if the sensor failed to record any data. If so, the Stored Procedure will delete that row.

* ### modified_3.csv is the final CSV file that you will be using to in the SQL Server.