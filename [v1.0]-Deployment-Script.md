#Overview#

The purpose of this script is to transition the box from development to deployment. It has 4 tasks:

###Tasks###

1) Setting up the cron job: This is both editing the "crontab -e" files and moving files into the /etc/cron.weekly or /etc/cron.monthly folder.

2) Writing the version number to a .txt file stored in /home/ubuntu/version.txt: This is done through user input.

3) Changing the password to something stronger

4) Removing all unnecessary packages (such as vi or ssh)

Because this script changes the password and has the new password written in it, it will delete itself after running.