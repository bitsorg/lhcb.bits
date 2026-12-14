package: Lbcom
description: LHCb components shared by the applications
version: "%(tag_basename)s"
tag: "v40r4"   # LHCb stack RTA/2026.12.04 (LCG 108c)
source: https://gitlab.cern.ch/lhcb/Lbcom.git
requires:
  # LbcomDependencies.cmake
  - LHCb
  - AIDA
  - Boost
  - GSL
  - ROOT
build_requires:
  - lhcb-toolchains
  - "GCC-Toolchain:(?!osx)"
  - bits-recipe-tools
  - CMake
  - ninja
license: GPL-3.0-only
# What its modulefile adds (PostInstall), for the build environment too (init.sh):
# a package built or tested on it sees what bits enter gives. Not GAUDI_PLUGIN_PATH:
# unset, Gaudi finds plugins on LD_LIBRARY_PATH, and a project's build its own.
prepend_path:
  PYTHONPATH: "$LBCOM_ROOT/python"
  ROOT_INCLUDE_PATH: "$LBCOM_ROOT/include"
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
    -DBUILD_TESTING=OFF
}

function PostInstall() {
  cat >> "$MODULEFILE" <<EoF
prepend-path PYTHONPATH        \$PKG_ROOT/python
prepend-path ROOT_INCLUDE_PATH \$PKG_ROOT/include
prepend-path GAUDI_PLUGIN_PATH \$PKG_ROOT/lib
EoF
}
