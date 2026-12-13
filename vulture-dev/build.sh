#!/usr/bin/env bash
# Cross-build tupi_vins and run its regression tests under QEMU.
#   vulture-build [armhf|aarch64] [fast|extended|none]
# armhf is the RV1106G3 (Cortex-A7); it is the default.
# Run from the tupi_vins checkout. Output goes to build-<arch>/.
set -euo pipefail

arch="${1:-${VULTURE_ARCH:-armhf}}"
[[ "$arch" == arm64 ]] && arch=aarch64
suite="${2:-fast}"
cmake_dir="${VULTURE_CMAKE_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/cmake}"
build="build-$arch"

case "$suite" in
  fast) target=ov_host_tests_fast; label=(-LE extended) ;;
  extended) target=ov_host_tests; label=(-L extended) ;;
  none) target=all; label=() ;;
  *) echo "suite must be fast, extended or none" >&2; exit 2 ;;
esac
[[ -f "$cmake_dir/$arch-linux.cmake" ]] || { echo "no toolchain for $arch" >&2; exit 2; }

tests=ON; [[ "$suite" == none ]] && tests=OFF
cmake -S . -B "$build" -G Ninja \
  -DCMAKE_TOOLCHAIN_FILE="$cmake_dir/$arch-linux.cmake" \
  -DCMAKE_PROJECT_INCLUDE="$cmake_dir/project-include.cmake" \
  -DCMAKE_BUILD_TYPE=Release -DCMAKE_CXX_COMPILER_LAUNCHER=ccache \
  -DENABLE_ROS=OFF -DENABLE_ARUCO_TAGS=ON -DDISABLE_MATPLOTLIB=ON \
  -DOV_INIT_CERES_FREE=ON -DBUILD_OV_EVAL=OFF -DOV_BUILD_CALIB=ON \
  -DOV_CORE_BUILD_TESTS=$tests -DOV_INIT_BUILD_TESTS=$tests \
  -DOV_MSCKF_BUILD_TESTS=$tests -DOV_ZCALIB_BUILD_TESTS=$tests
cmake --build "$build" --target "$target" --parallel "$(nproc)"

if [[ "$suite" != none ]]; then
  # Emulated tests are several times slower than native ones.
  ctest --test-dir "$build" --output-on-failure --no-tests=error \
    --parallel "$(nproc)" --timeout "${VULTURE_TEST_TIMEOUT:-3000}" "${label[@]}"
fi
