#!/bin/bash
# Builds the patched 3.0.26 firmware (tag gest1) in Omi's pinned CI image and
# packages an app-only BLE update. Usage: ./build-mod.sh <tag>
# Needs fw-3026-mod/v2.9.0 (the SDK workspace) to exist already.
set -e
TAG=${1:-gest1}
IMG=ghcr.io/zephyrproject-rtos/ci:v0.26.13@sha256:b0ac6334d1926cd0971a0a444f7adc6dd020e88ee3ce865aa070b6475a3ac4eb
cd "$(dirname "$0")"
docker run --rm -e TAG="$TAG" -v "$PWD/fw-3026-mod:/omi/firmware" -w /omi/firmware "$IMG" bash -c '
set -euo pipefail
export SOURCE_DATE_EPOCH=0 PYTHONHASHSEED=0 TZ=UTC LC_ALL=C.UTF-8
export CMAKE_BUILD_PARALLEL_LEVEL=2 NINJAFLAGS=-j2
git config --global --add safe.directory "*"
pip3 install --quiet ecdsa==0.19.0 2>/dev/null || pip3 install --quiet --break-system-packages ecdsa==0.19.0
python3 scripts/check_cv1_mtu.py omi/src/lib/core/transport.c
cd v2.9.0
west zephyr-export
BASE=$(sed -n "s/^CONFIG_MCUBOOT_IMGTOOL_SIGN_VERSION=\"\(.*\)\"/\1/p" ../omi/omi.conf)
printf "CONFIG_BT_DIS_FW_REV_STR=\"%s+%s\"\nCONFIG_MCUBOOT_IMGTOOL_SIGN_VERSION=\"%s\"\n" "$BASE" "$TAG" "$BASE" > /omi/firmware/mod-extra.conf
cat /omi/firmware/mod-extra.conf
west build -o=-j2 -b omi/nrf5340/cpuapp /omi/firmware/omi --sysbuild -d build --pristine always \
  -- -DBOARD_ROOT=/omi/firmware -Domi_CONF_FILE=/omi/firmware/omi/omi.conf -Domi_EXTRA_CONF_FILE=/omi/firmware/mod-extra.conf
cd /omi/firmware
python3 scripts/dev_ota.py --tag "$TAG" --out /omi/firmware/out-"$TAG" --package-only v2.9.0/build/dfu_application.zip
'
