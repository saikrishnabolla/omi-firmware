#!/bin/bash
# Prepare a fresh source tree, optionally build a CV1 application. No device access.
set -euo pipefail
cd "$(dirname "$0")"
base=${1:?Pass an absolute path to stock 3.0.26 firmware and a new tag or --prepare}
tag=${2:?Specify a new tag or --prepare}
[[ $base == /* && -f $base/scripts/ci/build-cv1.sh && -d $base/boards/omi ]] || exit 1
if [[ $tag != --prepare ]]; then
    [[ $tag =~ ^[A-Za-z0-9][A-Za-z0-9-]{0,31}$ && ! -e images/Omi_CV1_OTA_v3.0.26+${tag}.zip ]] || {
        echo 'Choose a new tag, for example gest12.' >&2; exit 1;
    }
fi
root=$PWD
(cd "$base" && shasum -a 256 -c "$root/stock.sha256")
grep -Fxq 'CONFIG_MCUBOOT_IMGTOOL_SIGN_VERSION="3.0.26"' source/omi/omi.conf
mkdir -p .build
work=$(mktemp -d "$root/.build/cv1.XXXXXX")
echo "Workspace: $work"
rsync -a --exclude='.git' --exclude='v2.9.0' --exclude='build' --exclude='out-*' \
    --exclude='__pycache__' "$base/" "$work/"
cp -R source/omi "$work/"
cp verify.py "$work/"
cd "$work"
python3 scripts/check_cv1_mtu.py omi/src/lib/core/transport.c
if [[ $tag == --prepare ]]; then exit 0; fi
printf 'CONFIG_BT_DIS_FW_REV_STR="3.0.26+%s"\nCONFIG_MCUBOOT_IMGTOOL_SIGN_VERSION="3.0.26"\n' "$tag" > mod-extra.conf
image=ghcr.io/zephyrproject-rtos/ci:v0.26.13@sha256:b0ac6334d1926cd0971a0a444f7adc6dd020e88ee3ce865aa070b6475a3ac4eb
docker run --rm -i -e TAG="$tag" -v "$work:/omi/firmware" -w /omi/firmware "$image" bash -s <<'BUILD'
set -euo pipefail
export SOURCE_DATE_EPOCH=0 PYTHONHASHSEED=0 TZ=UTC LC_ALL=C.UTF-8
export CMAKE_BUILD_PARALLEL_LEVEL=2 NINJAFLAGS=-j2
pip3 install --quiet ecdsa==0.19.0 || pip3 install --quiet --break-system-packages ecdsa==0.19.0
fw=$PWD
mkdir v2.9.0
cd v2.9.0
west init -m https://github.com/nrfconnect/sdk-nrf --mr v2.9.0 .
revision=7787b264984022cda64d9629278942053e6462a5
git -C nrf fetch --depth=1 origin "$revision"
git -C nrf checkout --detach "$revision"
west update -o=--depth=1 -n
west zephyr-export
west build -o=-j2 -b omi/nrf5340/cpuapp "$fw/omi" --sysbuild -d build --pristine always \
    -- -DBOARD_ROOT="$fw" -Domi_CONF_FILE="$fw/omi/omi.conf" -Domi_EXTRA_CONF_FILE="$fw/mod-extra.conf"
cd "$fw"
PYTHONPATH=scripts/ci python3 - <<'PY'
import os
from pathlib import Path
from cv1_release import repackage
from verify import verify
version = '3.0.26+' + os.environ['TAG']
target = Path(f'Omi_CV1_OTA_v{version}.zip')
repackage('v2.9.0/build/dfu_application.zip', target, include_network=False)
verify(target, version)
PY
BUILD
echo "$work/Omi_CV1_OTA_v3.0.26+$tag.zip"
