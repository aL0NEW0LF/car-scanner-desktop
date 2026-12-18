#!/usr/bin/env sh
# System libraries GPUI needs to build on Debian/Ubuntu (X11, Wayland,
# keyboard handling, fonts). CI and the release workflow run this too.
set -eu

sudo apt-get update
sudo apt-get install -y --no-install-recommends \
  pkg-config \
  libxkbcommon-dev libxkbcommon-x11-dev \
  libwayland-dev \
  libx11-dev libx11-xcb-dev \
  libxcb1-dev libxcb-randr0-dev libxcb-shm0-dev libxcb-xfixes0-dev \
  libfontconfig-dev libfreetype-dev \
  libvulkan1
