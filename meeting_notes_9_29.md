### S&T
* Thomas
    * Current goal: communicate with a CPU from Arty using SerDes
    * Having difficulty with test environment. Another board with which to communicate would be useful.
    * Dr. Lerner: Look for custom SerDes IP for Vivado
        * By next week: Decide specifics for this design (# pins, diff. vs. single-ended)
* Satya
    * Dual database design, real-time (MongoDB) and archive quality (MySQL)
    * Possibly want to stream data into MongoDB then into MySQL
    * Overall, trying to isolating data coming in from nodes and data being inserted into the database
* Rishab
    * Dr. Lerner: Starting point could be a sanity check communication between the video algorithm and S&T board
        * Could be as simple as checking that # of blacked out pixels is below a reasonable threshold
* Jude
    * Dr. Lerner: node's ssl can only be compromised with access to certificate and node
    * Authenticating firmware - disable firmware updates until authentication of updates works