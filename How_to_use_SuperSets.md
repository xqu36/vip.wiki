## A DOCUMENTATION ON HOW CREATE GRAPH WIDGETS USING SUPERSETS
___________________________________________________________________________

### 1)	Download 40k_export_with_id.csv from github

     a.	Go to https://github.gatech.edu/llerner3/vip
     b.	Click on the drop down bar “Branch:” and select “VIP_Fall2017”
     c.	Click on the folder “server”
     d.	Click on the folder “dash_board/expressproject”
     e.	Click on “40k_export_with_id.csv” and download the file.

### 2)	Convert the timestamp and id using the python script on github

     a.	This step was necessary bc superset couldn’t recognize our time format.
     b.	The python script is somewhere on github “VIP_Fall2017” page
     c.	I wrote my own script; it’s pretty easy. If you can’t find it on githib or need help writing it, email me         at suinyun@gatech.edu

### 3)	Make the db file 

     a.	download sqlite3, if you don’t already have it. Instructions found: http://www.sqlitetutorial.net/download-install-sqlite/
     b.	run sqlite (type in the following onto your terminal (Macs);):
                   i. sqlite3
                   ii. .mode csv
                   iii. .import /Users/whateverDirectoryTheCsvFileIsSaved/40k_export_with_id.csv tabl
                   iv. .clone /Users/whateverDirectoryYouWantThisDBfileSaved/database.db
 
### 4)	link the db file to supersets as a database

     a.	install supersets: https://superset.incubator.apache.org/installation.html
     b.	to run the dashboard, type “superset runserver” onto your terminal
     c.	go to the link they give you, it looks like (picture below) 


     d.	from the website, go to Sources>Databases>+(create a new database/ top right)>for SQL Alchemy URI, put ‘sqlite:////Users/whateverDirectoryTheDBfileIsStored/database.db’, and test connection>check “Expose in SQL Lab and Allow Run Sync”

### 5)	add a table
     a.	go to Sources>Tables>+(create a new table/top right)>choose which Database you want and table name. (don’t worry about Schema)

### 6)	edit the table:
     a.	go to ‘List Columns’ > check in the following:
                Node: Groupable, Filterable
                Time: Is temporal
                Pedestrians: Sum
     b.	go to ‘List Metrics’ and add metrics… example below for specifics (picture below)

### 7)	make a slice! 
     a.	Choose the appropriate datasource (tabl), start from ‘Table View.’ You can always play around with the graph format later
     b.	For Time, Since 1 year ago until now with Time Grain Month worked the best for me
     c.	Group by Node or id, and choose the appropriate Metrics
     d.	Click on “Query” on the top left. If you have a perfect looking graph, save it! 
     e.	Make a new dashboard if you don’t already have one while saving your slice.
     f.	Keep making new graphs using different metrics and expand your dashboard!

## ISSUES & WHAT ACTUALLY WORKED

### So as you can see in the issue [#276](https://github.gatech.edu/llerner3/vip/issues/276), there were a few issues. 

     Issue #1: After I made the graph, I saw that the entire data for PCM was not existent. Turns out that the “40k_export_with_id.csv” didn’t have all the data we need. So I had to download 600MB big csv file with an advisor’s permission. If you can log in to techcities, export the ‘all.csv’  using the scripts on the website. If you can’t get it to work, then just honestly ask the advisors for help.

     So just replace step 1 with this. Step 2 is already taken care of, because the ‘all.csv’ file is already fixed regarding the node id names and timestamps. Continue the remaining steps. 
