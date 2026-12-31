#!/bin/bash
# Builds the unmodified 3.0.26 firmware inside Omi's pinned CI image.
set -e
IMG=ghcr.io/zephyrproject-rtos/ci:v0.26.13@sha256:b0ac6334d1926cd0971a0a444f7adc6dd020e88ee3ce865aa070b6475a3ac4eb
cd "$(dirname "$0")"; D=${FWDIR:-firmware}
docker run --rm -v "$PWD/$D:/omi/firmware" -w /omi/firmware "$IMG" bash scripts/ci/build-cv1.sh
