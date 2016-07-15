#Overview#

The purpose of this script is to transition the box from development to deployment. It has 3 tasks:

###Tasks###

1) Setting up the cron job: This is both editing the "crontab -e" files and moving files into the /etc/cron.weekly or /etc/cron.monthly folder.

2) Changing the password to something stronger

3) Removing all unnecessary packages (such as vi or ssh)

Because this script changes the password and has the new password written in it, it will delete itself after running.