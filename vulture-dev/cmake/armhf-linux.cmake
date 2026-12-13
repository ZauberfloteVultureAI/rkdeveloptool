# Cross toolchain for the RV1106G3 (Cortex-A7, ARMv7-A, NEON/VFPv4, hard float)
# using Ubuntu multiarch (arm-linux-gnueabihf, glibc). Target binaries (tests,
# try_run) run through QEMU user-mode emulation of a Cortex-A7, so an
# instruction the chip lacks fails the test instead of passing unnoticed.
set(CMAKE_SYSTEM_NAME Linux)
set(CMAKE_SYSTEM_PROCESSOR arm)
set(CMAKE_C_COMPILER arm-linux-gnueabihf-gcc)
set(CMAKE_CXX_COMPILER arm-linux-gnueabihf-g++)
set(CMAKE_LIBRARY_ARCHITECTURE arm-linux-gnueabihf)

# tupi_vins appends -march=armv8.2-a to CMAKE_CXX_FLAGS on every cross build.
# The per-configuration flags come later on the compiler command line, so the
# Cortex-A7 selection is repeated there and wins.
set(VULTURE_CPU_FLAGS "-march=armv7ve+neon-vfpv4 -mtune=cortex-a7 -mfloat-abi=hard")
foreach(lang C CXX)
  set(CMAKE_${lang}_FLAGS_INIT "${VULTURE_CPU_FLAGS}")
  foreach(cfg DEBUG RELEASE RELWITHDEBINFO MINSIZEREL)
    set(CMAKE_${lang}_FLAGS_${cfg}_INIT "${VULTURE_CPU_FLAGS}")
  endforeach()
endforeach()

set(CMAKE_FIND_ROOT_PATH /usr/arm-linux-gnueabihf /usr/lib/arm-linux-gnueabihf)
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY BOTH)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE BOTH)
set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE BOTH)
set(CMAKE_CROSSCOMPILING_EMULATOR qemu-arm-static -cpu cortex-a7)
set(ENV{PKG_CONFIG_LIBDIR} /usr/lib/arm-linux-gnueabihf/pkgconfig:/usr/share/pkgconfig)
