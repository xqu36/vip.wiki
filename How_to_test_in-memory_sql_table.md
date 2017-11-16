# How to test in-memory sql table

## [To modify database](https://github.gatech.edu/llerner3/vip/wiki/How-to-get-modified-database(csv)%3F)
     1, Download 40k_export_with_id.csv, DateConvert_new.py, Improved_Database.py, and sql_convert.py
     2, Make sure you have python version 3.5 or higher
     3, run DateConvert_new.py in python 3.5 or higher, you will get modified_1.csv.
     4, run Improved_Datebase.py in python 3.5 or higher, you will get modified_2.csv.
     5, run sql_convert.py in python 3.5 or higher, you will get modified_3.csv.
     6, modified_3.csv is the final version with no empty column, correct timestamp and new column location.

## To implement modified database to in-memory SQL table
    1, download all files in SQL_Server_Scripts from vip github
    2, make sure you have SSMS(SQL Server management studio) 2017 version
    3, import In-Memory Database in query and execute it
    4, uncomment
 
         **ALTER DATABASE vip_1 ADD FILEGROUP vip_1 CONTAINS MEMORY_OPTIMIZED_DATA**
         **ALTER DATABASE vip_1 ADD FILE (name='vip_1_mod1'**
         **filename='C:\Program Files\Microsoft SQL Server\MSSQL13.SQLEXPRESS\MSSQL\DATA\vip_1_mod1') TO FILEGROUP vip_1**

    5, change filename ( check the route in your own computer)
    6, choose uncomment three lines and execute it.
    7, after setup in-memory SQL table, we need to import modified_3.csv database now
    8, Right click database, choose tasks, choose import data… from the side menu
    9, choose a data source for the data you want to import from the drop down
    10, define the formatting of your data source. You can use this window to experiment with the formatting. Where the table looks correct click Next
    11, Enter the details of your MSSQL database, if you run in local, you only need to click next
    12, select the tables you wish to import(vip_1), then click Next
    13, click execute, you can successfully import our modified database

## To implement SQL agent
    1, change all service to automatic
    2, search sql agnet and open it
    3, right click sql agent and choose job 
