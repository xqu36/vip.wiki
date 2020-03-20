# How to use the modified CSV file in SQL Server
* Go to [https://github.gatech.edu/llerner3/vip/tree/VIP_Fall2017](https://github.gatech.edu/llerner3/vip/tree/VIP_Fall2017).
* Navigate to server -> dash_board/expressproject -> SQL_Server_Scripts and download the following files:
    * Bulk_Insert.sql
    * In-Memory Database.sql
    * Stored Procedure.sql

* Got to [https://www.microsoft.com/en-us/sql-server/sql-server-downloads](https://www.microsoft.com/en-us/sql-server/sql-server-downloads) and download the **SQL Server Developer Edition** (Only work for Windows, not for Mac)

* Open SSMS (SQL Server Management Studio), connect it to your local server.
    * Usually when you open SSMS, it will connect to SQL Server using your windows authentication.

* Create a Database:
    * Expand the SQL Instance that is currently being shown there. 
    * Right click on **Databases** and select **New Database...**
    * Under **General**, for the **Database Name** enter some name you want to use. 
    * The click **OK** at the bottom and this will create your database.

* Expand **Databases** and you should see your database that you just created.
    * Click on the **New Query** on the navigation bar. 
    * When a new query window opens, you will see a drop down on the top left of the window that says either **master** or **your database name**.
    * If it says **master**, change it to **your database name**.

* Copy paste the SQL script from the **In-Memory Database.sql** file.

* We are trying to create an **In-Memory** table and not a regular **Disk** table.
    * Read this post to understand more about disk and in-memory tables. 
    * [Link](https://stackoverflow.com/questions/25802521/difference-between-in-memory-databases-and-disk-memory-database)

* #### By default, the tables are created on disk. In order to change that, run these two commands before you execute the code from In-Memory Database.sql:
      ALTER DATABASE **your database name** ADD FILEGROUP vip_1 CONTAINS MEMORY_OPTIMIZED_DATA
      ALTER DATABASE **your database name** ADD FILE (name='vip_1_mod1', filename='C:\Program Files\Microsoft SQL Server\MSSQL13.SQLEXPRESS\MSSQL\DATA\vip_1_mod1') TO FILEGROUP vip_1

* Once the above two commands run successfully, execute the **CREATE TABLE** code.

* After that code is completed successfully, open the Bulk_Insert.sql file and copy-paste it to another query window. 

* Edit the current path to the path where your **modified_3.csv** file is located.
    * That code should execute successfully. 

* ## You now have successfully created a database with an in-memory table and data populated in it.