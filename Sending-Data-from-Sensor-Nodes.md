# Sending Data from Sensor Nodes

The command-line utility written to encrypt and send files to the server is called ssendf.sh, short for Securely SEND File. It takes a single argument: the relative path to the file you want to encrypt and send. 

For the script to work, keep it in the same directory as its accompanying files: 

     pubkey.pem -> the server's public keyfile, 

     DoubleEncrypt.py -> the python encryption script

The only dependencies for the python script it PyCrypto, which can be installed with pip, or any other python package managers

## Usage

Again, to execute the script, just run it with the relative path of the desired file:

    ./ssendf.sh data.json