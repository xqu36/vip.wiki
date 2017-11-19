* Search on your laptop for **SQL Server Configuration Manager**

* Click on SQL Server Services:
    * Right click on SQL Server Agent
    * Select **Properties**
    * Click on **Service** tab 
    * Set **Start Mode** to Automatic.
    * Click **Apply** and then **OK**.

* Then do the following:
    * Right click on **SQL Server**
    * Click on **Restart**

* Open SSMS, connect to your Instance and then in the left side bar, there should be a option called: **SQL Agent**.
    * Expand that option.
    * Click on **Job**.
    * Right click and choose **Properties**.

* In the window that opens:
    * Click on the **Steps** option.
    * Click on the **New** button. 

* In New job page:
    * Type a job step name like vip_1 or something else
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
    * Click OK, you are successful create a new job
      

* Click on **Schedule** to create a new schedule
      * Change type to recurring
      * Change time interval to what you want
      * You also can choose the finish time
      * Click Ok, you are successful create a new schedule
* Click ok, and you are successful create a automatic job for delete data in certain time interval