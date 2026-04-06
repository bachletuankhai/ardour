#!/bin/bash
# Builds Ardour natively on Windows using MSYS2.
# This script is meant to be run inside the "MSYS2 MINGW64" or "MSYS2 UCRT64" terminal.
# It does NOT use the --freebie flag, thus avoiding the paywall (silence) restriction.

set -e

echo "Installing required MSYS2 dependencies..."
# Update pacman and install dependencies
# Many of these are standard for GTK and audio applications.
pacman -S --needed --noconfirm \
    base-devel \
    git \
    python \
    mingw-w64-x86_64-toolchain \
    mingw-w64-x86_64-pkgconf \
    mingw-w64-x86_64-gtk2 \
    mingw-w64-x86_64-gtkmm \
    mingw-w64-x86_64-glibmm \
    mingw-w64-x86_64-libxml2 \
    mingw-w64-x86_64-libsndfile \
    mingw-w64-x86_64-libsamplerate \
    mingw-w64-x86_64-fftw \
    mingw-w64-x86_64-boost \
    mingw-w64-x86_64-dlfcn \
    mingw-w64-x86_64-curl \
    mingw-w64-x86_64-libarchive \
    mingw-w64-x86_64-suil \
    mingw-w64-x86_64-lilv \
    mingw-w64-x86_64-liblo \
    mingw-w64-x86_64-taglib \
    mingw-w64-x86_64-rubberband \
    mingw-w64-x86_64-vamp-plugin-sdk \
    mingw-w64-x86_64-aubio \
    mingw-w64-x86_64-lrdf

echo "Configuring waf for MSYS2 native Windows build..."
# NOTE: The --freebie flag is INTENTIONALLY OMITTED to produce an unrestricted version.
# The --cxx17 flag is typically needed for modern boost/glibmm under GCC 10+
./waf configure \
    --cxx17 \
    --optimize

echo "Building Ardour..."
./waf -j$(nproc)

echo "Build complete."
echo "You can launch the executable with: cmd //c \"build\\gtk2_ardour\\ardour-X.Y.exe\""
