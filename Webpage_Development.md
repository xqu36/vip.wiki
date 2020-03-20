## Webpage Development
***
The webpage was created using Express.js (A framework of Node.js). 

The current Webpage has the following pages:
* 1. Welcome Page
* 2. About
* 3. Contact
* 4. A list of Nodes
* 5. Individual Node Information

#### Welcome Page:
The Welcome page is just a plain HTML page while the other pages are a part of ejs. This is the Welcome Page.
![Welcome](https://github.gatech.edu/storage/user/8182/files/0d31d348-20a1-11e7-92c2-0a72761e6cff)

#### About:

On the top right corner of the Welcome page, is an icon - About. This dashboard icon redirects the user to [this page](http://www.vip.gatech.edu/teams/configurable-computing-embedded-systems)

#### Contact:

There is a Contact form for the user to fill out in case they have any questions or concerns they want to ask the us.

#### List of Nodes:

This is a page where all the currently deployed nodes are listed. Each node display takes up a whole page. The CSS code has been written in such a way that, when the user hovers over the image, the opacity of the image is increased and a button shows up prompting the user to view detailed data about that particular node.

![Node](https://github.gatech.edu/storage/user/8182/files/0a777540-20a1-11e7-8af8-12b8f8b8740b)
![Hover](https://github.gatech.edu/storage/user/8182/files/0f1e3f2a-20a1-11e7-8c8a-798cf795af17)


#### Individual Node Information:

This is the page where the user gets to view more data, graphs and the location of the node. 
![Map](https://github.gatech.edu/storage/user/8182/files/0f76640c-20a1-11e7-9d3f-969a14d06a5b)
![Graph](https://github.gatech.edu/storage/user/8182/files/0fe733da-20a1-11e7-8e7b-e6a27877aeac)

#### Approach to Displaying the Data in the Table:

The MySQL queries were hard to get around. Currently the same MySQL query is used for displaying the data in the table as well as for creating the graphs. First, we decided to display the following columns:
* 1. Timestamp
* 2. Temperature
* 3. Pressure
* 4. Altitude
The MySQL query came down to this:

`SELECT Timestamp, Temp, Pressure, Altitude FROM nodes_list WHERE Identity like '0010354e60daf05c' ORDER BY Timestamp DESC limit 100` 

This created some problems in displaying the graphs since the timestamp would be in this format: `Thu Mar 30 2017 23:15:55 GMT -0400 (EDT)`. 
This format was not readable by the graphing script. Hence this following updated MySQL query was written:

`SELECT DATE_FORMAT(Timestamp,\'%m-%d-%Y\') as D, Timestamp, Temp, Pressure, Altitude, vis, Pedestrians, CameraStatus FROM nodes_list WHERE Identity like '0010354e60daf05c' ORDER BY Timestamp DESC limit 100`.

This gave us the option to just select the date as D and use that format for graphs while we used the normal Timestamp for displaying the data. 

#### Approach to Graphing the Data:

Once we were able to display the data in the table, we looked into generating graphs with the same data. Some of the options that we pursued to generate graphs were:
* 1. Chartjs
* 2. D3.js
* 3. Google Charts

Out of the above three, Google charts was the most easy to implement and easy to learn as the documentation and examples were good.

The same query that was used to display data in the table was used to generate the graphs. The following is the code for generating one graph:

    function drawChart() {
        var local_data = <%- JSON.stringify(data) %>;
        data_array = [['Time', 'Temperature']].concat(local_data.map(x=>[x.date, parseFloat(x.temp)]))
        chart_data = google.visualization.arrayToDataTable(data_array)
        var options = {
          curveType: 'function',
          legend: { position: 'bottom' }
        };
        var chart = new google.visualization.LineChart(document.getElementById('curve_chart'));
        chart.draw(chart_data, options);
      }

The above code generates a graph for Temperature. The x-axis is displaying only the date while the y-axis displays the temperature. The same approach was used in creating the other graphs as well.


***
The MySQL query and the javascript code that was used to generate the graphs is as follows:

    app.get('/node1', function (req, res) {
		connection.query("SELECT DATE_FORMAT(Timestamp,\'%m-%d-%Y\') as D, Timestamp, Temp, Pressure, Altitude, vis, Pedestrians, CameraStatus FROM nodes_list WHERE Identity like '0010354e60daf05c' ORDER BY Timestamp DESC limit 100",
		    function (err, rows, fields) {
		        if (err) {
		            console.log(err);
		        }
			else {
			    var idArray = [];
		            rows.forEach(function (row) {
		                idArray.push({
					date: row.D,
					time: row.Timestamp,
					temp: row.Temp,
					pre: row.Pressure,
					alt: row.Altitude,
					visu: row.vis,
					ped: row.Pedestrians,
					camera: row.CameraStatus			
				});
		            });
		            res.render('ind_nodes/node1.ejs', {data: idArray, myMap: linksManager});
			}
		    }
		);
	});

In the code above, each row of the function is added to an array with a mapped variable. This array is rendered to the ejs file where the elements of the array can be accessed by just typing: `arrayName[i].variable`

***

#### Improvements and Future Works:

* 1. In the location where the table of data is displayed, the user should be given an option of selecting the date and time range of data and also the number of rows they want to see. 
* 2. Instead of displaying the data in the small container location, a pop-up box would be better to display large data. 
* 3. For graphs, not all the information is useful. So maybe the webpage should only show relevant and useful graphs.
* 4. Maybe a different MySQL query can be used for the graphs. A query that is hard coded, rather then giving options to the user.  
* 5. Format the table to display the data neatly, such that only date is displayed or just time or anything relevant. 