#!/bin/bash
#
# Installs Nvidia drivers

set -x

# Install driver dependencies
echo "blacklist nouveau" | sudo tee /etc/modprobe.d/blacklist-nouveau.conf
echo 'omit_drivers+=" nouveau "' | sudo tee /etc/dracut.conf.d/blacklist-nouveau.conf

sudo apt-get install -y dkms pkg-config libglvnd-dev

# Install the new cuda-keyring package for driver network installation
DISTRO=$(lsb_release -r | awk '{print "ubuntu" $2}' | tr -d '.')
ARCH=$(uname -m)

cd /tmp
wget https://developer.download.nvidia.com/compute/cuda/repos/$DISTRO/$ARCH/cuda-keyring_1.1-1_all.deb
sudo dpkg -i cuda-keyring_1.1-1_all.deb
sudo apt-get update

# Install the driver
# sudo apt-get install -y nvidia-open
sudo apt-get install -y nvidia-driver-580-server-open

# Enable multiple-monitor support
# sudo apt-get install -y nvidia-xconfig # this tool is depricated in the latest open source drivers. I need to find another way of doing this...
# sudo nvidia-xconfig --preserve-busid --enable-all-gpus --connected-monitor=DFP-0,DFP-1,DFP-2,DFP-3
