# VultureAI cross-compilation + emulation environment.
# x86-64 host, ARM targets (aarch64 by default, armhf optional).
# Target libraries come from Ubuntu multiarch; target binaries run under
# QEMU user-mode emulation, so `ctest` works on a cross build.
FROM ubuntu:24.04

ARG TARGET_ARCHES="arm64"
ENV DEBIAN_FRONTEND=noninteractive

# Host tools, cross compilers, emulators, flashing tool.
RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates git cmake ninja-build ccache pkg-config python3 \
      build-essential crossbuild-essential-arm64 crossbuild-essential-armhf \
      qemu-user-static qemu-system-arm gdb-multiarch \
      libeigen3-dev opencl-headers \
      rkdeveloptool device-tree-compiler openssl file \
    && rm -rf /var/lib/apt/lists/*

# Target (foreign-architecture) libraries from ports.ubuntu.com.
# Keep this list to libraries. Packages that pull in a target-architecture
# compiler or binutils (pocl-opencl-icd, clang, ...) make apt remove the host
# and cross compilers; run those in an emulated arm64 container instead.
RUN sed -i '/^Types: deb/a Architectures: amd64' /etc/apt/sources.list.d/ubuntu.sources \
    && printf '%s\n' \
      'Types: deb' \
      'URIs: http://ports.ubuntu.com/ubuntu-ports/' \
      'Suites: noble noble-updates noble-security' \
      'Components: main universe' \
      'Architectures: arm64 armhf' \
      'Signed-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg' \
      > /etc/apt/sources.list.d/ubuntu-ports.sources \
    && for a in $TARGET_ARCHES; do dpkg --add-architecture "$a"; done \
    && apt-get update \
    && for a in $TARGET_ARCHES; do \
         apt-get install -y --no-install-recommends \
           libopencv-dev:$a libopencv-contrib-dev:$a libboost-dev:$a \
           ocl-icd-opencl-dev:$a || exit 1; \
       done \
    && command -v gcc aarch64-linux-gnu-g++ arm-linux-gnueabihf-g++ \
    && rm -rf /var/lib/apt/lists/*

COPY cmake /opt/vulture/cmake
COPY build.sh /usr/local/bin/vulture-build
ENV VULTURE_CMAKE_DIR=/opt/vulture/cmake \
    CCACHE_DIR=/work/.ci-cache/ccache-cross \
    CCACHE_BASEDIR=/work \
    OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1
WORKDIR /work
