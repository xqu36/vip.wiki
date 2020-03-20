* Cygwin-X
  * Download and run setup-x86.exe (32-bit installation) or setup-x86_64.exe (64-bit installation) from https://www.cygwin.com/
    * Select "xinit" package during installation
    * Select "openssh" during installation
  * Start the Cygwin-X/XWin Server
  * Open an XTerm
  * SSH with X11 forwarding (must be connected to "anyc.vpn.gatech.edu" VPN)
    * Example: "ssh -XY llerner3@configlab2.vip.gatech.edu"
  * Test X11 forwarding with the command "xeyes"