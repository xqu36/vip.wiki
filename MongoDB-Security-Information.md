1. What data is needed to be encrypted?

    a. The ​ data at rest​ is the one that is needed to be encrypted.(data over the network encryption can be dealt with later).

2. What encryption is currently used in our MongoDB?

    a. If encryption is enabled, the default encryption mode that MongoDB Enterprise uses is the ​ AES256-CBC​ (or 256-bit Advanced Encryption Standard in Cipher Block Chaining mode) via OpenSSL. AES-256 uses a symmetric key; i.e. the ​ same key​ to ​ encrypt and decrypt text​ .

3. How to make sure no one outside the team has access to the encryption keys?

    a. Disk encryption keys should be periodically rotated and changed, i.e., one system will host new/latest data, while the another system will host archived data. The encryption keys (master keys) for both these systems should be rotated and changed periodically to avoid any unauthorized access.

4. MongoDB enterprise supports FIPS 140-2.

    a. [Configure MongoDB for FIPS](https://docs.mongodb.com/v3.2/tutorial/configure-fips/).

5. Ways to implement disk encryption for MongoDB 3.2:

    a. Application level

    b. External file systems and disk encryption solutions

6. How does it work?

    a. Using the ​ Encrypted storage engine​ , the raw database content, referred to as plaintext, is encrypted using an algorithm that takes a random encryption key as input and generates ciphertext that can only be read if decrypted with the decryption key.

7. What storage engine is under the storage integration layer?

    a. WiredTiger (default for 3.0 and above)

8. In our case, the MongoDB has one database, so this database will have a separate encryption key, and the master key for the server will be stored externally. There are two ways to handle the master key:

    a. Local Key management via a keyfile
    
    b. Integration with a third party key management appliance via the KMIP protocol (recommended).

9. These two encryption keys must be rotated and changed at least once annually. (There is no performance hit)

10. The Encrypted storage engine is designed for operational efficiency and performance:

    a. Compatible with WiredTiger document level concurrency control and compression.

    b. Support for Intel’s AES-NI equipped CPUs for acceleration of the encryption/decryption process.

    c. As documents are modified, only updated storage blocks need to be encrypted, rather than the entire database., i.e., Encryption is performed at the page level to provide optimal performance. Instead of having to encrypt/decrypt the entire file or database for each change, only the modified pages need to be encrypted or decrypted.

11. Encryption at rest, when used in conjunction with transport encryption and good security policies that protect relevant accounts, passwords, and encryption keys, can help ensure compliance with security and privacy standards, including HIPAA, PCI-DSS, and FERPA.

12. KMIP may be open source to implement​ .

13. Since we do not want to use KMIP, we are going to be using a local key management via a key file.

14. This is the procedure to do it:

    a. Create the base64 encoded keyfile with the 16 or 32 character
string. You can generate the encoded keyfile using any method
you prefer. For example:

        i.`openssl rand -base64 32 > mongodb-keyfile`

    b. Update the file permissions.

        i.`chmod 600 mongodb-keyfile`

    c. To use the key file, start mongod with the following options:

        i.`mongod --enableEncryption --encryptionKeyFile mongodb-keyfile`

    d. Verify if the encryption key manager successfully initialized with the keyfile.

--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
# ENCRYPTED STORAGE ENGINE
________________________________________________________________________________________________________________________________________________________________________________________________________________________________
● MongoDB is has many layers:

    ○ Sharding
    
    ○ Replication

    ○ Query execution framework

    ○ Network
    
    ○ Storage integration layer (SIL), a.k.a storage api layer

● The SIL is the layer that handles the communication with whichever storage engine the database is using (MMap, WiredTiger, etc). In our case - WiredTiger which is the default storage engine that comes with MongoDB v3.0 and later.

● The SIL is used for thick grained concurrency, will also be useful when implementing encryption at rest

● The storage engine manages the on disk layout of data and also fine grain concurrency.

● Until now, third party vendors have been handling the encryption of data at rest on the disk. Now, MongoDB is creating its own encryption of data.

● Performance hit compared to low/unencrypted data. Based on user testing, the Encrypted storage engine minimizes performance overhead to around 15% (this can vary, based on data types being encrypted),
which can be much less than the observed overhead imposed by some filesystem encryption solutions.
Here is this link that gives a more clear explanation of the performance issue: [At-Rest Encryption in MongoDB 3.2: Features and Performance](https://www.mongodb.com/blog/post/at-rest-encryption-in-mongodb-3-2-features-and-performance)