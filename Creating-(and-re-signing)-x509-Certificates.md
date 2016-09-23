### Reference
[Canonical Certificates & Security Guide](https://help.ubuntu.com/lts/serverguide/certificates-and-security.html)

### In order to sign certs:

*(username)@configlabserver:/shares/AoT/certs*

> ./create_csr.sh

Password prompt here is necessary but unimportant, I usually use 'smartcities.'
**THIS PASSWORD WILL NEVER AGAIN BE USED AND DOES NOT COMPROMISE SECURITY.**

Enter the following after the prompts:
> US

> Georgia

> Atlanta

> GTRI

> CTISL

> (common name unique to host)

> lee.lerner@gtri.gatech.edu

> (enter)

> (enter)


> sudo ./sign.sh
> (Enter CA Key passphrase)*
> Y
> Y


_**The CA Key passphrase is a secret that is not distributed. It can be found (as of 7/12/2016) on a DVD by contacting**_
_**either Jay Danner (jay.danner.stu@gtri.gatech.edu / jaydanner@gmail.com) or Lee W. Lerner (lee.lerner@gtri.gatech.edu) or Mike Ruiz (mike.ruiz@gtri.gatech.edu).**_


At this point, you've created a new cert! Find it in /etc/ssl/newcerts.
It will be the latest in the serial numbers. The default length of the
validity of a cert is 365, as per /etc/ssl/openssl.cnf. Edit if necessary.

(This cert was signed by /etc/ssl/certs/cacert.pem and its
private ca key, /etc/ssl/private/cakey.pem.)

In order for this cert to begin working, see the following for the server/client.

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
