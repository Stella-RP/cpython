#!/usr/bin/env bash

sudo apt update

sudo apt install -y \
    build-essential \
    git \
    pkg-config \
    libssl-dev \
    zlib1g-dev \
    libbz2-dev \
    libreadline-dev \
    libsqlite3-dev \
    libffi-dev \
    liblzma-dev \
    tk-dev \
    uuid-dev \
    gdb \
    lcov \
    libncurses5-dev \
    libncursesw5-dev \
    xz-utils


set -e

echo "CLEAN"
make distclean || true

echo "CONFIGURE (free-threaded + optimizations)"
./configure \
    --prefix=$PWD/install \
    --enable-optimizations \
    --with-lto \
    --enable-shared \
    --disable-gil

echo "MAKE (PGO build will auto-run tests)"
make -j$(nproc) build_all

echo "MAKE INSTALL"
make -j$(nproc) install

echo "DONE"
echo "Python path: $PWD/install/bin/python3"