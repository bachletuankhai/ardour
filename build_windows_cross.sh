#!/bin/bash
# Cross-compiles Ardour for Windows from Debian/Ubuntu/WSL.
# This script uses mingw-w64 and waf to compile a Windows executable.
# It does NOT use the --freebie flag, thus avoiding the paywall (silence) restriction.

set -e

echo "Updating and installing required packages..."
sudo apt-get update
sudo apt-get install -y build-essential git python3 python-is-python3 \
    mingw-w64 gcc-mingw-w64-x86-64 g++-mingw-w64-x86-64 mingw-w64-tools \
    pkg-config yasm autoconf automake libtool gettext nsis

# Note: Ardour's official cross-compile setup relies on a pre-built dependency stack
# (which they normally provide in /home/ardour/win-stack-w64).
# Because building the entire stack from scratch is incredibly complex and takes hours,
# this script configures waf for a MinGW target. If you do not have the dependency stack,
# the MSYS2 native build is generally more practical for standalone compilation.

echo "Configuring waf for cross-compilation (Windows 64-bit)..."

# Assuming standard x86_64 mingw-w64 paths
export XPREFIX=x86_64-w64-mingw32
export CC=${XPREFIX}-gcc
export CXX=${XPREFIX}-g++
export CPP=${XPREFIX}-cpp
export AR=${XPREFIX}-ar
export LD=${XPREFIX}-ld
export NM=${XPREFIX}-nm
export AS=${XPREFIX}-as
export STRIP=${XPREFIX}-strip
export WINRC=${XPREFIX}-windres
export RANLIB=${XPREFIX}-ranlib
export DLLTOOL=${XPREFIX}-dlltool

# NOTE: The --freebie flag is INTENTIONALLY OMITTED to produce an unrestricted version.
./waf configure \
    --dist-target=mingw \
    --cxx17 \
    --optimize

echo "Building Ardour..."
./waf -j$(nproc)

echo "Build complete. Check the 'build' directory for output."
