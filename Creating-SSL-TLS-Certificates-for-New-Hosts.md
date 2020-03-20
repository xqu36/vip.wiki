### Reference
[Canonical Certificates & Security Guide](https://help.ubuntu.com/lts/serverguide/certificates-and-security.html)

### How to Create New Certificates
Certificates must be created and signed on the certificate authority. Currently, we host our own certificate authority in a physically secured lab at GTRI. Speak with a GTRI employee to access this server, called ```configlabserver```. Once access to the certificate authority has been granted, the useful script are located in ```/shares/configlab/VIP/certs```.

First, send a request to sign a new certificate to the certificate authority (as superuser):
```
sudo ./create_csr.sh
```
This script will prompt you for a password which is necessary but unimportant. For example, use 'techcities.' **This password will never be used for any future purposes and knowledge of its plaintext value poses zero risk.** The script will then prompt for some information to be included in the newly signed certificate. For each of the fields, use the following values:

|Field                   |Value                           |
|------------------------|--------------------------------|
|Country Name            |US                              |
|State or Province Name  |Georgia                         |
|Locality Name           |Atlanta                         |
|Organization Name       |GTRI                            |
|Organizational Unit Name|CTISL                           |
|Common Name             |certificate destination hostname|
|Email Address           |lee.lerner@gtri.gatech.edu      |

Once this script exits it is time to have the certificate authority actually sign the new certificate. But first, take note of the two files created in the current directory, ```server.csr``` and ```server.key```. It might be a good idea to rename these according to the host on which they will be used. Now sign the certificate. To do so, run the signing script with superuser privileges:
```
sudo ./sign.sh
```
The script will prompt for a passphrase.**The CA Key passphrase is a secret that is not distributed.** It can be accessed (as of 9/23/2016) by contacting either Jay Danner (jay.danner.stu@gtri.gatech.edu / jaydanner@gmail.com), Lee W. Lerner (lee.lerner@gtri.gatech.edu), or Mike Ruiz (mike.ruiz@gtri.gatech.edu).

At this point, you've created and signed a new cert! The cert was signed by /etc/ssl/certs/cacert.pem and its private CA key, /etc/ssl/private/cakey.pem. Find it in /etc/ssl/newcerts. It will be the latest in the serial numbers. The default length of the validity of a certificate is 365 days, as defined in /etc/ssl/openssl.cnf. This can be altered if necessary.

In order for this certificate to be used it must be placed into the appropriate location for a host using it. This host could be a remote sensor node, a backend database, static file-hosting server, or any other service working within the mesh of objects. See the following for the sensor data server/client configuration:

### SERVER:

*Note: let's call the directory the server is running from $dir.
You'll need,

In $dir,
*  cacert.pem. This is copied directly from /etc/ssl/certs/cacert.pem.

In $dir/smartcities:

* a cert generated via the steps above. Will come out as 0x.pem, rename it to smartcities.pem. Trim the .pem through a text editor to remove all text above "----- BEGIN CERTIFICATE ------"
* server.key (used to generate the server.csr above)

In $dir/nodeX:

* same cacert.pem copied from /etc/ssl/certs/cacert.pem
* a cert generated via the steps above. Will come out as 0x.pem, rename it to nodeX.pem. Trim the .pem through a text editor to remove all text above "----- BEGIN CERTIFICATE ------"
* server.key (used to generate the node server.csr above)

**Note: these two server.csr's and server.key's are DIFFERENT from one another. The cacert.pem is the same.**

### CLIENT:

* Place the folder $dir/nodeX onto the node's filesystem, where threadedpoll.py (or other data delivery script) is running.
The scripts will reference the certs used in those folders to verify and send data.
