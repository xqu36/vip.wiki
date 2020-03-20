* ### In the main page, change SSMS agent to automatic

* ### Open SSMS agent(This is a build in services when you install SSMS)

* ### Go to side bar and right click **sql agent**, choose **job**, and then click **properties**.

* ### In new job properties, click **steps** page, and then choose **New** button

* ### In New job page:
      *Type a job step name like vip_1 or something else
      *Copy Stored Procedure.sql code:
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
      * Clike Ok, you are successful create a new job
      

* ### Click on **schedule** to create a new schedule
      * Change type to recurring
      * Change time interval to what you want
      * You also can choose the finish time
      * Click Ok, you are successful create a new schedule
* ### Click ok, and you are successful create a automatic job for delete data in certain time interval