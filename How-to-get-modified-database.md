# How to get modified database(csv)? 
 
* ### Go to [https://github.gatech.edu/llerner3/vip/tree/VIP_Fall2017](https://github.gatech.edu/llerner3/vip/tree/VIP_Fall2017), make sure you are on branch VIP_Fall2017. 

* ### Go to folder server -> dash_board -> expressproject.
      Download 40k_export_with_id.csv, DateConvert_new.py, Improved_Database.py, and sql_convert.py on your desktop

* ### Make sure you have python version 3.5 or higher. If not, go to [https://www.python.org/downloads/](https://www.python.org/downloads/) and download one.

* ### After you have all stuff, run DateConvert_new.py in python, and you will get a csv file named modified_1.csv
      DateConvert_new.py is a python script which change timestamp in "MM-DD-YY Hour-Mins-Secs"

* ### Run Improved_Datebase.py in python, and you will get a csv file named modified_2.csv
      Improved_Datebase.py is a python script which get rid of all empty columns in csv file

* ### Run sql_convert.py in python, and you will get a csv file named modified_3.csv
      sql_convert.py is a python script which add columns location and flag.
          *location is a new parameter that shows where the sensor get this data from
          *flag is a new parameter that shows if the sensor miss any data point, it will change flag to 1. 
           Then, in-memory sql table will ignore this row automatically.

* ## modified_3.csv is the final version for using in testing in-memory SQL table.