* ### Go to [https://github.gatech.edu/llerner3/vip/tree/VIP_Fall2017](https://github.gatech.edu/llerner3/vip/tree/VIP_Fall2017), and make sure you are in branch VIP_Fall2017
* ### Go to folder server -> dash_board -> expressproject -> SQL_Server_Scripts and download all files in it

* ### Make sure you have SSMS(SQL Server management studio) 2017 version. If not, you can download in [here](https://docs.microsoft.com/en-us/sql/ssms/download-sql-server-management-studio-ssms): Bulk_Insert.sql, Database.sql, In-Memory Database.sql and Stored Procedure.sql.

* ### Open SSMS, connect it to your local server.

* ### Import file In-Memory Database in query and execute it

* ### Uncomment

     **ALTER DATABASE vip_1 ADD FILEGROUP vip_1 CONTAINS MEMORY_OPTIMIZED_DATA**
     **ALTER DATABASE vip_1 ADD FILE (name='vip_1_mod1'**
     **filename='C:\Program Files\Microsoft SQL Server\MSSQL13.SQLEXPRESS\MSSQL\DATA\vip_1_mod1') TO FILEGROUP vip_1**

      Change filename in those comment out line. You can find the path in your own computer.

* ### Choose uncomment three lines and execute it

* ### After setup in-memory SQL table, we need to import modified_3.csv database now

* ### Go to side bar and find database. Right click database, choose tasks, choose import data… from the side menu

* ### Choose a data source for the data you want to import from the drop down

* ### Define the formatting of your data source. You can use this window to experiment with the formatting. Where the table looks correct click Next

* ### Enter the details of your MSSQL database, if you run in local, you only need to click next

* ### Select the tables you wish to import(vip_1), then click Next

* ### Click execute, you can successfully import our modified database