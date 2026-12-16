package: PRConfig
description: LHCb data package PRConfig (performance and regression test configuration)
version: "%(tag_basename)s"
tag: "v1r120"
source: https://gitlab.cern.ch/lhcb-datapkg/PRConfig.git
build_requires:
  - bits-recipe-tools
license: GPL-3.0-only
# What its modulefile adds (PostInstall), for the build environment too (init.sh):
# a package built or tested on it sees what bits enter gives. Not GAUDI_PLUGIN_PATH:
# unset, Gaudi finds plugins on LD_LIBRARY_PATH, and a project's build its own.
env:
  PRCONFIGROOT: "$PRCONFIG_ROOT/PRConfig/%(version)s"
  PRCONFIGOPTS: "$PRCONFIG_ROOT/PRConfig/%(version)s/options"
prepend_path:
  PYTHONPATH: "$PRCONFIG_ROOT/PRConfig/%(version)s/python"
---
#!/bin/bash -e
# Installed as <prefix>/PRConfig/<version>, where LHCb's find_data_package looks
# (the module puts <prefix> on CMAKE_PREFIX_PATH); the module sets what its xenv sets.
. $(bits-include ModuleRecipe)
MODULE_OPTIONS="--cmake"
dest="$INSTALLROOT/PRConfig/$PKGVERSION"
mkdir -p "$dest"
rsync -a --exclude .git "$SOURCEDIR"/ "$dest"/
MakeModule
cat >> "$MODULEFILE" <<EoF
setenv PRCONFIGROOT \$PKG_ROOT/PRConfig/$PKGVERSION
setenv PRCONFIGOPTS \$PKG_ROOT/PRConfig/$PKGVERSION/options
prepend-path PYTHONPATH \$PKG_ROOT/PRConfig/$PKGVERSION/python
EoF
