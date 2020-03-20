Have a situation in which you are correctly receiving DHCP offers, but still can't ping that pesky 8.8.8.8? Look no further than: your Cisco router probably has a Cellular profile that is still running default.

### Important things to note:
- You will need a *mini* USB connector (not micro!)
- USB connection will be found behind a removable metal plate on the 829.
- You will need a terminal emulator for a serial connection. I recommend PuTTY.
-- Baud rate: 9600, check 'device manager' in Windows to see the COM port.
-- Either port that shows up (Enhanced or Standard) should work.
- You will have a SIM card in your router, visible where the Mini cable plugs in (behind the metal plate). Note which slot it is in, 0 or 1. This determines your `unit` number. For these examples we will assume `0`.

### Important commands:
- `enable` - provides restricted commands.
- `write` - writes configurations to memory. If you fail to `write` after significant changes, get ready to feel silly.
- `?` - Display the help menu of available commands.

### General troubleshooting commands:
- `show cellular 0 profile`
- `show cellular 0 network`
- `show cellular 0 radio`
- `show cellular 0 connection`
- `show ip int br`
-- This should display the link connections of all your interfaces. Check Cellular 0. If it does NOT have an IP, you will need to create a new Cellular profile and enable it.

### Creating new cellular profile:

1) `cellular 0 lte profile create 1 internet.m2m.com none ipv4`

2) Overwrite existing profile.

3) Confirm.

4) Enter config mode: `config t`

5) `int cellular 0`

5) `shut`

6) `no shut`

7) `exit` & `exit`

8) `write`


Reboot, and you should be good to go with a new profile. Test with `ping 8.8.8.8`.
