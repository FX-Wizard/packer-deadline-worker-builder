#!/bin/bash
#
# Install NFS, SMB

set -x

if command -v apt-get &> /dev/null; then
    # Debian/Ubuntu
    sudo apt-get update
    sudo apt-get install -y nfs-common smb-utils
elif [ -f /etc/redhat-release ]; then
    # RHEL/CentOS/Fedora
    if command -v dnf &> /dev/null; then
        sudo dnf install -y nfs-utils smb-utils
    else
        sudo yum install -y nfs-utils smb-utils
    fi
else
    echo "Unsupported OS"
    exit 1
fi
