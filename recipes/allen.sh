package: Allen
description: The LHCb HLT1 on GPUs, built for the CPU
version: "%(tag_basename)s"
tag: "v9r4"   # LHCb stack RTA/2026.12.04 (LCG 108c)
source: https://gitlab.cern.ch/lhcb/Allen.git
requires:
  # AllenDependencies.cmake; TARGET_DEVICE is CPU without a CUDA compiler
  - Rec
  - AIDA
  - tbb
  - fmt
  - zeromq
  - libsodium
  - libgit2
  - Python
  - Catch2
  - jsonmcpp
  - Boost
  - rangev3
  - yamlcpp
  - pybind11
  - ROOT
  # Python modules its python packages import
  - pyeda
  - lxml
  - pyzmq
build_requires:
  - lhcb-toolchains
  - "GCC-Toolchain:(?!osx)"
  - bits-recipe-tools
  - CMake
  - ninja
  # its tests: gaudi_add_pytest (pytest)
  - pytest
license: Apache-2.0
# What its modulefile adds (PostInstall), for the build environment too (init.sh):
# a package built or tested on it sees what bits enter gives. Not GAUDI_PLUGIN_PATH:
# unset, Gaudi finds plugins on LD_LIBRARY_PATH, and a project's build its own.
env:
  ALLEN_INSTALL_DIR: "$ALLEN_ROOT"
prepend_path:
  PYTHONPATH: "$ALLEN_ROOT/python"
  ROOT_INCLUDE_PATH: "$ALLEN_ROOT/include"
---
#!/bin/bash -e
. $(bits-include CMakeRecipe)
MODULE_OPTIONS="--bin --lib --cmake"

function Configure() {
  # LHCb's compilation flags for the platform (opt, dbg, opt+g), with the defaults'
  # CMAKE_BUILD_TYPE unset so they decide; the externals are this package's dependencies.
  env -u CMAKE_BUILD_TYPE cmake -S "$BITS_CMAKE_SRC" -B "$BITS_CMAKE_BUILD" -G Ninja \
    -DCMAKE_TOOLCHAIN_FILE="$LCG_TOOLCHAINS_DIR/bits-toolchain.cmake" \
    -DLCG_PLATFORM="${LCG_PLATFORM:-$EFFECTIVE_ARCHITECTURE}" \
    -DCMAKE_INSTALL_PREFIX="$INSTALLROOT" \
    -DBUILD_TESTING=ON -DSTANDALONE=OFF   # v9r4 sets up test targets even without tests
}

function PostInstall() {
  cat >> "$MODULEFILE" <<EoF
prepend-path PYTHONPATH        \$PKG_ROOT/python
prepend-path ROOT_INCLUDE_PATH \$PKG_ROOT/include
prepend-path GAUDI_PLUGIN_PATH \$PKG_ROOT/lib
setenv ALLEN_INSTALL_DIR       \$PKG_ROOT
EoF
}
