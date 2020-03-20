# Setting up the Server

There are four main parts to the server:
* The Apache Server -> this forwards all incoming traffic to our Node.js server
* The Node.js Server -> this handles all file uploads coming from the sensor nodes
* The decsend.sh script -> this takes the uploaded files, decrypts them, and send them to MongoDB
* The MongoDB Server -> this stores all of the sensor node data
Each part requires some setup or installation.

## The Apache Server

This souldn't require any installation, as most of the distros we're working have the latest version of Apache running on them by default. However, you will have to get the modification/site that proxies all traffic through to Node.js.

To do this, take the `node-app.conf` file from the server directory of the repository. You'll have to move it to your machine's `/etc/apache2/sites-available/` directory, and then run the commands:

    a2dissite default-000
    a2ensite node-app
    service apache2 reload

This disables the default Apache site, enables the custom proxy site, and restarts the server
If you try and access your localhost now, it should say something along the lines of "Service Unavailable"

## The Node.js Server

This step is pretty simple. First you need to get the nodejs package (and just in case, the node package manager):

    sudo apt-get install nodejs
    sudo apt-get install npm


Then move to the fup directory and run

    sudo nodejs fup.js

This will start the node sever, and if you go to your localhost now, you should see a file upload page.

## The MongoDB Server

Follow the instructions [here](https://docs.mongodb.org/manual/tutorial/install-mongodb-enterprise-on-ubuntu/), and once you're done, you have a working MongoDB server!

## The decsend.sh Script

The `decsend.sh` is located in the server/fup/uploads directory along with the `DoubleDecrypt.py` script and the server's private key file `privkey.pem`
Before you start using this script, make sure you have inotify-tools installed:

    sudo apt-get install inotify-tools

And you should be good to run the script:

    ./decsend.sh

It doesn't take any arguments, and listens for incoming files to dispatch.
Just make sure that this script, the Apache server, the Node.js server, and MongoDB are all running and you should be good.