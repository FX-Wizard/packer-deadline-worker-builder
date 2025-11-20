#!/bin/bash

DEADLINE_PATH=/opt/Thinkbox/Deadline10/bin
DEADLINE_INI=/var/lib/Thinkbox/Deadline10/deadline.ini

# This is how you're supposed to set the settings but it don't work
$DEADLINE_PATH/deadlinecommand -nogui -SetIniFileSetting ConnectionType Remote
$DEADLINE_PATH/deadlinecommand -nogui -SetIniFileSetting ProxyRoot renderqueue.deadline.internal:4433
$DEADLINE_PATH/deadlinecommand -nogui -SetIniFileSetting ProxyUseSSL True
$DEADLINE_PATH/deadlinecommand -nogui -SetIniFileSetting ProxySSLCA $DEADLINE_PATH/ca.crt
$DEADLINE_PATH/deadlinecommand -nogui -SetIniFileSetting ClientSSLAuthentication NotRequired

# Tried this but it also don't work
$DEADLINE_PATH/deadlinecommand -nogui -ChangeRepository Proxy renderqueue.deadline.internal:4433


sudo sed -i 's/^ConnectionType=.*/ConnectionType=Remote/' /var/lib/Thinkbox/Deadline10/deadline.ini
sudo sed -i 's/^ProxyRoot=.*/ProxyRoot=renderqueue.deadline.internal:4433/' /var/lib/Thinkbox/Deadline10/deadline.ini
sudo sed -i 's/^ProxyUseSSL=.*/ProxyUseSSL=True/' /var/lib/Thinkbox/Deadline10/deadline.ini
sudo sed -i 's/^ProxySSLCA=.*/ProxySSLCA=True/' /var/lib/Thinkbox/Deadline10/deadline.ini
sudo sed -i 's/^ClientSSLAuthentication=.*/ClientSSLAuthentication=NotRequired/' /var/lib/Thinkbox/Deadline10/deadline.ini

# Restart Deadline Worker with new settings
$DEADLINE_PATH/deadlineworker -shutdown
$DEADLINE_PATH/deadlineworker -nogui
