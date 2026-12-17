package: lhcb-stack-test
version: "1"
description: LHCb's stack test - a Gaudi event loop and the projects' configuration up to DaVinci (bits build --run-tests)
requires:
  - DaVinci
build_requires:
  - bits-recipe-tools
  - "GCC-Toolchain:(?!osx)"   # the stack's libstdc++, also when the packages it tests are reused
  - CMake
license: GPL-3.0-only
---
#!/bin/bash -e
##############################
. $(bits-include BitsRecipe)
##############################
MODULE_OPTIONS="--none"
##############################
function Prepare() { true; }   # no sources: the stack it tests is its requirements

# Under bits build --run-tests only, offline (no input data): an empty Gaudi event loop
# through gaudirun.py, then the Python configuration of LHCb's projects up to DaVinci,
# each a ctest test. Its hash changes with any package of the stack, so it is tested
# again whenever one does.
function UnitTest() {
  [ -n "${BITS_RUN_TESTS:-}" ] || return 0
  mkdir -p stack && cat > stack/loop.py << 'LOOP' &&
from Configurables import ApplicationMgr
ApplicationMgr(EvtSel="NONE", EvtMax=10, TopAlg=[])
LOOP
  cat > stack/CMakeLists.txt << 'STACK' &&
cmake_minimum_required(VERSION 3.16)
project(LhcbStackTest NONE)
enable_testing()
add_test(NAME GaudiEventLoop COMMAND gaudirun.py ${CMAKE_SOURCE_DIR}/loop.py)
add_test(NAME Configuration COMMAND python -c "import PyConf, Moore, DaVinci")
STACK
  cmake -S stack -B stack/build &&
  ctest --test-dir stack/build --output-on-failure --no-tests=error --timeout "${BITS_TEST_TIMEOUT:-1500}" \
    ${BITS_TEST_RESULTS:+--output-junit "$BITS_TEST_RESULTS/junit.xml"}
}
