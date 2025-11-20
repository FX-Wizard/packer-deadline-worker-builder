#!/bin/bash
#
# Install Blender

set -x

# Install dependencies
sudo apt install -y libxrender1 libxxf86vm1 libxfixes3 libxi6 libxkbcommon0 libsm6 libgl1 libegl1

# Download installer
curl -o blender.tar.xz https://mirrors.iu13.net/blender/release/Blender4.5/blender-4.5.3-linux-x64.tar.xz

# Extract blender
mkdir -p blender
tar -xf blender.tar.xz -C blender --strip-components=1