## Using MongoDB to Store Sensor Data

### Reference
* [Prodution Notes](https://docs.mongodb.com/manual/administration/production-notes/)
* [Security Checklist](https://docs.mongodb.com/manual/administration/security-checklist/)
* [Configuration Hardening](https://docs.mongodb.com/manual/core/security-mongodb-configuration/)

### Installation and Setup
MongoDB offers both community and enterprise editions. Per the version 3.2 release notes, encryption of the database is only supported in the enterprise edition so that is what we will be using. Although we do not intend to ever have data that could identify an individual stored on the sensor nodes the database should still be kept secure. MongoDB's provided [setup guide](https://docs.mongodb.org/manual/tutorial/install-mongodb-enterprise-on-ubuntu/) describes the rest of the setup procedure. As of 9/26/2016, the [production server](http://techcities.vip.gatech.edu) is pinned to version 3.2.9 to maintain a known system configuration.

#### Configuring MongoDB
Having secure communication between the sensor nodes and the server is only as secure as the database where the sensor data ends up residing. MongoDB uses symmetric encryption with its data, meaning that the same key is used for encrypting and decrypting the database. MongoDB recommends interfacing with key management software as it is required for regulatory compliance. For now, local key files will be used. In the future, switching to a key manager will be trivial.

##### Creating a Keyfile
MongoDB uses base64-encoded strings with a length of 16 or 32 characters as keyfiles. Generate such a keyfile with ```openssl rand -base64 32 > mongodb-keyfile``` and place it in a folder that will be accessible by user mongodb. I created a new directory, ```/home/mongodb/``` and placed the keyfile in it. The permissions of the keyfile must be set so that only user mongodb can access it. As root, ```chown -R mongodb:mongodb /home/mongodb/``` followed by ```chmod 600 /home/mongodb/mongodb-keyfile``` accomplish this.

##### Setting Up an Encrypted Database
If you followed the [guide](https://docs.mongodb.org/manual/tutorial/install-mongodb-enterprise-on-ubuntu/) from MongoDB's website, then you should have already started and stopped your server. This creates ```/etc/mongod.conf```, the default configuration file for MongoDB. We would like MongoDB to encrypt its database, so we add the following settings:
```
# encryption management
security:
  enableEncryption: true
  encryptionCipherMode: AES256-CBC
  encryptionKeyFile: /home/mongodb/mongodb-keyfile
```
The next time we start MongoDB with ```sudo service mongod start``` it will see the changes to the configuration file and use the generated key to encrypt the database. You can verify that MongoDB is up and running by checking the log in ```/var/log/mongodb/mongod.log```. Confirm that the server is listening for incoming connections by seeing a line similar to
```
2016-02-10T15:07:57.685-0500 I NETWORK  [initandlisten] waiting for connections on port 27017
```
in your log. MongoDB is now listening and storing incoming data in an encrypted database.

**Note:** If you previously launched the mongod service and actually created data then that data will need to be remove before mongod will reinitialize the encrypted database. Solve this with a backup and then ```rm -rf /var/lib/mongodb```

##### Enabling User Authorization
In addition to storing the "data-at-rest" in an encrypted format it is useful to require a password to actually make changes to the contents of the database. This is done by adding an administrative user account and enabling authorization in ```/etc/mongod.conf```. For more detailed instructions, see [this document](https://docs.mongodb.com/manual/tutorial/enable-authentication/). Once an administrative user is set up that account can be used to create other roles as needed. Speak with Dr. Lee Lerner or Mike Ruiz if for some reason you need to access the administrative MongoDB account. Note that the admin account is only used for user management. To control an individual database, a user account must be created in it with the appropriate permissions. The aforementioned link details this procedure.

##### Using SSL
MongoDB runs as a daemon service called mongod. Clients then connect to mongod to access and/or modify data. In the mongod configuration file, ```/etc/mongod.cont```, a certificate authority certificate, client certificate, and private key are specified. mongod passes these parameters to OpenSSL to verify that its clients have been issues a certificate by the same authority that issued mongod itself a certificate.

##### Example Configuration File
```
# mongod.conf

# for documentation of all options, see:
#   http://docs.mongodb.org/manual/reference/configuration-options/

# Where and how to store data.
storage:
  dbPath: /var/lib/mongodb
  journal:
    enabled: true
#  engine:
#  mmapv1:
#  wiredTiger:

# where to write logging data.
systemLog:
  destination: file
  logAppend: true
  path: /var/log/mongodb/mongod.log

# network interfaces
net:
  port: 27017
  bindIp: 127.0.0.1
  ssl:
    mode: requireSSL
    PEMKeyFile: /home/mongodb/security/mongodb/mongodb.pem
    CAFile: /home/mongodb/security/configlabca.crt
# Disabled CRLFile until an old cert is blacklisted
#    CRLFile: /home/mongodb/security/compromised_nodes.pem

#processManagement:

security:
  authorization: enabled
  enableEncryption: true
  encryptionCipherMode: AES256-CBC
  encryptionKeyFile: /home/mongodb/security/mongodb/mongo_private_key

#operationProfiling:

#replication:

#sharding:

## Enterprise-Only Options:

#auditLog:

#snmp:

```

### Posting Data to the Database
Remote sensor nodes post data to MongoDB via a Python SSL server listening on port 50008. Sending data to this server is outside the scope of this document. Only the process of inserting data into MongoDB from the SSL server is described here.
#### Running the SSL Server
The SSL server is implemented in a Python script running on ```techcities.vip.gatech.edu```. To increase reliability, this script is run as an Ubuntu upstart job configured in ```/etc/init/sensorsslserver.conf```. Operate the script as follows:
* Start the service: ```sudo service sensorsslserver start```
    * This enables the service indefinitely until it crashes due to an error. This is persistent across reboots.
* Stop the service: ```sudo service sensorsslserver stop```
    * If it exists, the currently running instance of the upstart job is terminated.
* Restart the service: ```sudo service sensorsslserver restart```
    * As one might imagine, this is equivalent to ```sudo service sensorsslserver stop; sudo service sensorsslserver start```
* Get service status: ```sudo service sensorsslserver status```
    * If it exists, returns the PID of the currently running sensorsslserver.

#### Script Functionality
When started, the sensorsslserver securely connects to MongoDB as the user ```python_ssl_server```. Starting at this point, regular status messages are added to the ```log``` collection of the ```incoming_sensor_data``` database. Once authenticated to MongoDB, the sensorsslserver binds a socket to port 50008 on the host's IP and begins listening for incoming connections.

Incoming connections are always checked against an SSL context. When a new connection arrives, sensorsslserver checks that is has the certificate authority's certificate, a client certificate, and a client key. If these parameters are validated then the socket is wrapped in an SSL context. An initial handshake occurs and then the sensorsslserver attempts to get a data packet from the client. If successful, the data is then inserted into MongoDB.