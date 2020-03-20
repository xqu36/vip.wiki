# Database Integration For Webpage

Below is described the process of taking data received from the node sensors in the MongoDB and importing it into a MySQL database.

For the dashboard (and most websites in general), languages used are HTML, CSS, and JavaScript. Within JavaScript there is a plugin for Node.js (module _node-mysql_) which allows for remote querying, addition, removal, and dropping of a MySQL database through JavaScript syntax. Use of this module is intuitive and much more well documented than its MongoDB counterpart which is why it is favored.

Use of this module allows dashboard developers to query any data entry in the database (so long as it is populated (see below)) which is useful for displaying tables and graphs.

# Inserting Data From MongoDB to MySQL
## Stage 1: Exporting MongoDB
The first step in populating a MySQL database with entries from a MongoDB is to export the MongoDB with however many entries necessary. Exact commands for this are specific for size of export, but a general export script for all data in the MongoDB is as follows:

```shell
sudo mongoexport --ssl --sslCAFile security/configlabca.crt --sslPEMKeyFile security/mongodb/mongodb.pem --host techcities.mongodb -u 'python_ssl_server' -p 'inwoocFeewEdHoc' --authenticationDatabase 'incoming_sensor_data' -d incoming_sensor_data -c incoming_sensor_data --sort '{_id: -1}' --limit 400000 --type=csv --fields Identity,Timestamp,Latitude,Longitude,Altitude,Temp,Pressure,COAvg,dB,Pedestrians,uv,ir,vis,TotalPedestrians,CameraStatus --out ./test_export.csv
```

which is executed in the Techcities SSH. Once the CSV export has been created, move the file to a directory with the **dateConvert** and **fileSplit** Python scripts.

## Stage 2: Running dateConvert.py
Now that a CSV export of the MongoDB exists, run the **dateConvert.py** Python script to parse through this file. In dateConvert.py, the filename of the file being read is **export.csv** (the CSV export). After running, a new file, **edit.csv**, is created.

dateConvert.py is a script which parses through each line of the CSV export and alters the formatting of the date column of the CSV. In MongoDB, the format of dates is DAY MON DD HH:MM:SS YYYY; however, the date format for dates in MySQL is YYYY-MM-DD HH:MM:SS. If the date is not in this format, then the line of data cannot be imported into MySQL simply because MySQL does not understand the format. This is why the script is required. After the formatting, the new line is written to edit.csv.

dateConvert.py also checks if 'Thread' is in the current line being iterated over. This is required because a certain node in this project incorrectly outputs data to the MongoDB and instead of outputting an appropriate value, it outputs the string 'Thread is exitting: CTRL-C to terminate application.' Because of the spacing of this string, it throws of the parsing of the lines, so a separate case for this type of line is needed. Meaning, whenever a line containing the word 'Thread' is reached, this data should be disregarded and not written to edit.csv.

At the end of stage 2, only the edit.csv file is needed for the following stages.

## Stage 3: Running fileSplit.py
In this stage, run **fileSplit.py** on **edit.csv**. In this step, we divide the CSV export into smaller CSV exports. This is required because in the next step, files of a certain size are only accepted, and going through this process decreases file size. This step may not necessarily occur because the CSV edit.csv is under 2048 KB, but in case it isn't, this step is crucial.

In fileSplit.py, the script goes through edit.csv line by line, and creates new files for every 15,000 lines in edit.csv. This means after the script is done running (assuming there are N lines in edit.csv), there will be _ceil_(N / 15000) files which contain chunks of the data held within edit.csv. For example, if edit.csv had 400,000 entries, fileSplit will produce 27 files labelled edit0.csv, edit1.csv, ..., edit26.csv.

With 15,000 lines to a file, each file comes to just under 2 MB (~2024 KB each), and this satisfies the restriction in the next stage.

## Stage 4: Importing via PHPMyAdmin
Log into **PHPMyAdmin** (link depends on machine being used as it's localhost specific) using root as username and its corresponding password. After logging in, select the correct database from the presented list.

At this point, a new page with tabs Structure, SQL, Search, Query, Export, Import, ..., Designer, and Central Columns should appear. Choose the appropriate table on this page within the Tables list. If the MySQL table is populated, entries of the database should fill the lower three quarters of the screen.

To import into this table, select the **Import** tab near the top of the page. Click on the Browse... button and select whichever CSV file created in stage 3. Note: PHPMyAdmin allows the CSV file to be either compressed or uncompressed--if compressing, make sure that the **.tar** compression format is used alone before browsing for files.

Make sure under the **Partial import** tab, that the checkbox contained is **NOT** checked. Since the CSV file sizes are so near the maximum, importing takes a rather long time, and if this option is checked, occasionally imports can be terminated prematurely.

If uncompressed, the file format spinner should auto-change to CSV, otherwise change it to **CSV**. Under the **Format-specific options** tab, make sure the following is entered:

Columns separated with: ,

Columns enclosed with: ,

Columns escaped with: ,

Lines terminated with: \n

And make sure **Do not abort on INSERT error** is checked. Click **Go**, and wait for the import to finish.

## Stage 5: Using node-mysql
After importing via PHPMyAdmin, the data should now be in the MySQL database selected in stage 4. At this point, using the node-mysql module should be successful in connecting, querying, and interacting with the specified database.

To connect to a MySQL database via node-mysql, use the following:

```javascript
var mysql = require('mysql');
// setup database information
var connection = mysql.createConnection({
  host     : 'localhost',
  user     : 'root',
  password : 'PASSWORD',
  database : 'DATABASE_NAME'
});

// connect to database
connection.connect(function(err) {
  if (!err) {
    console.log('SUCCESS\nConnected to database');
  } else {
    console.log('ERROR could not connect to database');
  }
});
```

To query the database, use the following:

```javascript
connection.query("SELECT * FROM nodes_list WHERE Identity like '0010354e60daf05c'", function (err, rows, fields) {
    if (err) {
        console.log(err);
    } else {
        console.log(rows);
    }
});
```