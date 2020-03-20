## Cryptographic Keys in Use
Various keys are used for a multitude of purposes on the sensor node.
### Firmware Encryption/Decryption
This is a symmetric key used to protect the version number embedded in new firmware versions. It is used by the development server to encrypt a plaintext version number of the form VIP_PROJECT_VERSION=X.X and embed the result into the firmware image. The same key is then programmed into the ZedBoard's QSPI with U-Boot at memory location 0x1312D64. Upon booting, the customized U-Boot in the board's current firmware will access the key at that location and use it to decrypt the version number of any firmware updates queued for installation by the sensor node. It is important to note that because of these two use cases multiple versions of the key are required. One should be a plaintext ASCII-formatted representation of the key for use by the firmware-embedding Python script while the other should be a hexadecimal-encoded version of the key to be programmed directly into the QSPI memory.
 
|Type|Length  |
|----|--------|
|AES |128 bits|

### Software Package Encryption/Decryption
This is a symmetric key used to protect the software package of sensor data programs. It is used by the development server to encrypt a tarball containing the applications to be mounted as a ramdisk when the sensor node boots. The same key is embedded into the firmware image as initialized, memory-mapped block RAM. Upon booting, a script runs that reads the symmetric key from the BRAM location. If the software package is successfully authenticated, the package is subsequently decrypted and mounted. It is important to note that because of these two use cases multiple versions of the key are required. One should be a plaintext ASCII-formatted representation of the key for use in the tarball encryption while the other should be a hexadecimal-encoded, properly-formatted version of the key to be programmed directly into the QSPI memory.

|Type|Length  |
|----|--------|
|AES |256 bits|

### Software Package Signing/Authentication
This is an asymmetric key used to authenticate the software package of sensor data programs. It is used by the development server to sign a tarball containing the applications to be mounted as a ramdisk when the sensor node boots. The same key is embedded into the firmware image as initialized, memory-mapped block RAM. Upon booting, a script runs that reads the asymmetric key from the BRAM location. Then, this key is used to authenticate the present software package and continue the boot process if successful. It is important to note that because of these two use cases multiple versions of the key are required. One should be a plaintext ASCII-formatted representation of the key for use in the tarball signing while the other should be a hexadecimal-encoded, properly-formatted version of the key to be programmed directly into the QSPI memory.

|Type|Length   |
|----|---------|
|RSA |1024 bits|

### Root Certificate Authority Master Key
This is moreso a password than a key, but nonetheless it is important enough to note here. This password is required by the root certificate authority (configlabserver) to issue certificates for new sensor nodes or backend servers. The password is securely held by Mike Ruiz.
### Data Submission Certificate
This is a certificate issued by the certificate authority to be used by a Python script running on the sensor nodes. The script presents this certificate to the backend SSL server certified by the same authority as itself.
### Data Reception Certificate
This is a certificate issued by the certificate authority to be used by an SSL socket server running on techcities.vip.gatech.edu. The sensor nodes use this certificate to verify that they are sending data to a server certified by the same authority as itself.
### Database Encryption Key
This is a key used to encrypt the data when it is "at rest" in MongoDB. The key location is referenced by the MongoDB configuration file on techcities.vip.gatech.edu and should not be moved.