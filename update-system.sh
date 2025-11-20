#!/bin/bash
set -x

# Detect OS and update the system
if command -v apt-get &> /dev/null; then
    # Debian/Ubuntu
    sudo apt-get update
    sudo DEBIAN_FRONTEND=noninteractive apt-get -y -o Dpkg::Options::="--force-confdef" -o Dpkg::Options::="--force-confold" dist-upgrade
    sudo apt-get upgrade -y
elif [ -f /etc/redhat-release ]; then
    # RHEL/CentOS/Fedora
    if command -v dnf &> /dev/null; then
        sudo dnf update -y
    else
        sudo yum update -y
    fi
else
    echo "Unsupported OS"
    exit 1
fi
