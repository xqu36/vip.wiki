# Use the right version of MongoDB#
From what I can tell, most package managers that have MongoDB, carry a version without SSL capabilities. To get a version that does, download and install the latest version from <https://www.mongodb.com/lp/download/mongodb-enterprise> (it will make you fill out a form).

As of writing, the latest version of MongoDB is 3.2.1, this is all subject to change if a major update comes along.

# Run mongod with SSL enabled #
Once you have MongoDB installed, create a directory called `/data/db` (for Unix based machines, for Windows, create a directory called `C:\data\db`), this is where MongoDB stores the server files.
To run MongoDB using defaults, run:

    mongod

in the command prompt (Windows users make sure you have added `C:\mongodb\bin\' to your PATH). However, in order to also use MongoDB's SSL capabilities, you are going to have to set up an SSL certificate for the server first, this will allow any client connections to the server to verify that they are in fact talking to the right server. To do this, you will have to generate a separate private key and certificate file for the server. In the terminal enter:

    openssl req -new -x509 -days 365 -nodes -out mongodb-cert.crt -keyout mongodb-cert.key

This creates to files: the server's private key and the certificate (n.b. this is a self-signed certificate, and is not necessarily the most secure. For testing purposes this should suffice, but for deployment, we may want to use a Certificate Authority to get the server certificate), you'll need to `cat` them together to make the PEM key file that `mongod` requires:

    cat mongodb-cert.crt mongodb-cert.key > mongodb.pem

Now, to have the server use SSL, run `mongod` with the following flags:

    mongod --sslMode requireSSL --sslPEMKeyFile mongodb.pem

Now you have a server running with OpenSSL.