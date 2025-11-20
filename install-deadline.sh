#!/bin/bash
#
# Install Deadline Worker

set -x

# Download installer
DEADLINE_URL="https://thinkbox-installers.s3.us-west-2.amazonaws.com/Releases/Deadline/10.4/8_10.4.2.2/Deadline-10.4.2.2-linux-installers.tar"
curl -o deadline.tar $DEADLINE_URL

# Extract installer
tar -xf deadline.tar

# Install application
sudo ./DeadlineClient-10*-linux-x64-installer.run \
  --mode unattended \
  --repositorydir /mnt/deadline_repo \
  --connectiontype Remote \
  --launcherdaemon true \
  --daemonuser ubuntu \
  --noguimode true