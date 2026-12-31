# What we kept

The [images folder](../images/) contains ten custom builds and the stock 3.0.26 recovery package. We found `gest1` through `gest9` and `gest11`. We have no `gest10` package. The last build we verified on our pendant was `gest9`.

The two patches show the earlier button changes and the later work on 3.0.26. The old build scripts, `mod-extra.conf` and `dev_ota.py` are here for reference. They depend on a separate workspace. Use [the current build guide](../BUILD.md) for new work.

`omi-update.py.txt` is an incomplete updater. Its `omi-smp` helper is missing. We raised the minimum battery check to 50% in this copy. No script here needs to run to check the archived files.

We left out signing keys, recordings, device state, stock radio images and build caches. The [original project](https://github.com/BasedHardware/omi/tree/Omi_CV1_v3.0.26/omi/firmware) maintains the rest of the firmware. Check the base files against `stock.sha256` before applying our changes.
