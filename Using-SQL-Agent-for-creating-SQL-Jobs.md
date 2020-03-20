* Search on your laptop for **SQL Server Configuration Manager**

* Click on SQL Server Network Configuration -> Protocols for MSSQLSERVER
    * Right click on TCP/IP.
    * Click on Enable.
    * ![](https://github.gatech.edu/llerner3/vip/blob/VIP_Fall2017/server/dash_board/expressproject/Screenshots/6.PNG)

* Click on SQL Server Services:
    * Right click on SQL Server Agent
    * Select **Properties**
    * Click on **Service** tab 
    * Set **Start Mode** to Automatic.
    * Click **Apply** and then **OK**.
    * Do the same for SQL Server Browser.
    * ![](https://github.gatech.edu/llerner3/vip/blob/VIP_Fall2017/server/dash_board/expressproject/Screenshots/5.PNG)

* Then do the following:
    * Right click on **SQL Server**
    * Click on **Restart**

* Open SSMS, connect to your Instance and then in the left side bar, there should be a option called: **SQL Agent**.
    * Expand that option.
    * Click on **Job**.
    * Right click and choose **Properties**.
    * ![](https://github.gatech.edu/llerner3/vip/blob/VIP_Fall2017/server/dash_board/expressproject/Screenshots/1.PNG)

* In the window that opens:
    * Click on the **Steps** option.
    * Click on the **New** button. 

* In New job page:
    * ![](https://github.gatech.edu/llerner3/vip/blob/VIP_Fall2017/server/dash_board/expressproject/Screenshots/3.PNG)
    * Type a job step name like vip_1 or something else
    * Change the **Database** to the database that you want to use.
    * Copy Stored Procedure.sql code:
           USE vip_1
           GO

           CREATE PROCEDURE remove_error_data
           AS
	       DELETE
	       FROM dbo.nodes_data
	       WHERE Time_Stamp BETWEEN '2017-03-04 07:57:57.000' AND '2017-03-04 08:24:45.000';
              (you can change the delete method or change time interval, this is only use for
               test in-memory sql table works or not)
           GO
    * Click on the **Parse** button. You should not receive any error.
    * Click OK, you are successful create a new job
      

* Click on **Schedule** to create a new schedule
    * Change **Schedule Type** to - Recurring.
    * In the **Frequency** settings, set the interval to how often you want the job to run.
    * In the **Daily Frequency** settings, set the time and how often do you want it to run in a day.
    * You also can set the **Start Date** and **End Date**.
    * Click OK, you are successful create a new schedule
    * ![](https://github.gatech.edu/llerner3/vip/blob/VIP_Fall2017/server/dash_board/expressproject/Screenshots/4.PNG)

* Click OK, and you are successful create a automatic job for delete data in certain time interval

* We test it in local, and it works