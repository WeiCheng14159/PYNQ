#!/bin/bash

set -x
set -e

target=$1
script_dir="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

sudo cp -f $script_dir/xrt_setup.sh $target/etc/profile.d
ZOCL_LIB=$(ls $BUILD_ROOT/${PYNQ_BOARD}/petalinux_project/build/tmp/sysroots-components/*/zocl/lib 2>/dev/null | head -1)
if [ -z "$ZOCL_LIB" ]; then
    cd $BUILD_ROOT/${PYNQ_BOARD}/petalinux_project
    petalinux-build -c zocl
fi
sudo cp -rf $BUILD_ROOT/${PYNQ_BOARD}/petalinux_project/build/tmp/sysroots-components/*/zocl/usr $target
sudo cp -rf $BUILD_ROOT/${PYNQ_BOARD}/petalinux_project/build/tmp/sysroots-components/*/zocl/lib $target
