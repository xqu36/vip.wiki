What follows below is a list of suggested security measures for configuring a default Apache2 server on Ubuntu 14.04.

> Relevant Links:
* [Offical Apache Security Tips](http://httpd.apache.org/docs/2.4/misc/security_tips.html)
* [Official Apache SSL Guide](https://httpd.apache.org/docs/2.4/ssl/ssl_howto.html)
* [Ubuntu Guide to Setting Up HTTPD/SSL](https://help.ubuntu.com/lts/serverguide/httpd.html)

All modifications were made to the default configuration provided after apache2 is installed from Ubuntu's repositories.

##### Directory Structure
:(

##### apache2.conf
* `Timeout 300` -> `Timeout 60`
    * _5 minutes is excessive for timeout and allows too big a window for potential attacks. 60 may also be too large; this should be the smallest possible value._
* Restrict access to the entire filesystem, except for `/var/www`
```
<Directory "/">
        Require all denied
</Directory>

<Directory "/var/www">
        Require all granted
</Directory>
```
##### security.conf
* `ServerTokens Full` -> `ServerTokens Prod`
    * _`ServerTokens` directive controls what information the HTTP response header contains. At `Full`, you get information about active modules and OS type. `Prod` mode gives the smallest amount of information._
* `ServerSignature On` -> `ServerSignature Off`
    * _Provides information on server version and virtual host name on server pages._
* Restrict access to version control folders.
```
<DirectoryMatch "/\.git">
        require all denied
</DirectoryMatch>
```

##### Configuring SSL
