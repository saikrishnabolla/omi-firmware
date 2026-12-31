# Building and checking Cue firmware

## Which file do I need?

| Package | Use |
| --- | --- |
| [3.0.26+gest9](images/Omi_CV1_OTA_v3.0.26+gest9.zip) | Last verified on the pendant. Keep this exact package. We have no separate source snapshot for this build. |
| [3.0.26+gest11](images/Omi_CV1_OTA_v3.0.26+gest11.zip) | Later experiment. The saved build settings name this tag. We have not verified it on the pendant or reproduced its binary from source. |
| [Stock 3.0.26](images/Omi_CV1_OTA_v3.0.26.zip) | Original recovery package for a compatible CV1. Stock firmware changes how gestures work. |

These are application-only Bluetooth updates. Each ZIP already contains the signed application. Leave it zipped. Never substitute a bootloader, radio image or combined factory image.

## Where to edit

[source/omi](source/omi/) contains the 13 files changed from [BasedHardware/omi](https://github.com/BasedHardware/omi) under `omi/firmware/` in the December 10, 2026 working copy. The exact upstream commit is unknown. The files keep their original paths so you can compare them with stock. The rest of the upstream tree, keys and build tools stay outside Git.

- [Button gestures](source/omi/src/lib/core/button.c) and [vibration](source/omi/src/haptic.c): tap to toggle recording, double-tap for Inbox, hold for dictation and triple-tap for pairing. Avoid long holds during pairing because they can erase saved pairings.
- [Bluetooth](source/omi/src/lib/core/transport.c) and [settings](source/omi/omi.conf): one connection at a time. The experimental source allows four saved pairings and a 90-second pairing window.
- [Microphone](source/omi/src/mic.c), [mute](source/omi/src/lib/core/capture_mute.c) and [storage](source/omi/src/lib/core/storage.c): check these together when changing where audio goes.
- [Mac app](https://github.com/saikrishnabolla/cue/tree/main/Cue/Services/Pendant) and [tests](https://github.com/saikrishnabolla/cue/blob/main/CueTests/PendantTests.swift): check both sides when changing gesture timing or Bluetooth messages.

## Verify and build without a pendant

Run from the repository root. Python 3 can check the archived ZIP checksums, contents, board, version headers and Bluetooth revision strings offline. This checks for changes to the saved files. It does not authenticate the original signer.

```sh
python3 verify.py
```

For a build, use a trusted, clean copy of the upstream 3.0.26 `omi/firmware` directory. Supply its absolute path. `--prepare` checks the original 13 files against `stock.sha256`, copies the tree to a new ignored `.build/` folder, applies our files and runs the Bluetooth packet tests. It needs Python 3, rsync and a C compiler. A mismatch means stop and check the base version.

```sh
base="/absolute/path/to/omi/firmware"
./build.sh "$base" --prepare
```

For a full build, start Docker and choose a **new** tag. The example uses `gest12`. The container downloads the pinned Nordic 2.9.0 development tools and dependencies. Allow several GB of space. The script prints the new ZIP path. It never contacts a pendant. Keep the workspace private because the upstream tree contains signing material.

```sh
./build.sh "$base" gest12
```

Keep the signed numeric version at `3.0.26`. Only the Bluetooth revision gets the `+tag`. Raising the numeric version can block the stock recovery package. Changing a tag cannot recreate old source. Keep new work separate from the archived ZIPs until someone tests it and records the source commit and checksum.

## Installation and recovery

1. Get fresh, explicit **flash** approval for the exact device and ZIP before any upload, including recovery. Verify the ZIP first. Sync and check the Mac copies of recordings. Leave the card intact.
2. Confirm the model is Omi CV1, the running image is confirmed and its numeric version is `3.0.26`. Stop if any check fails. Charge to at least 50% and require `OMI_MIN_BATTERY=50` for any scripted update.
3. Disconnect Cue and the phone before connecting a single compatible Bluetooth updater. Use an updater that supports the CV1’s MCUboot image management protocol and the custom pairing requirements. The old local `omi-update.py` depended on a missing `omi-smp` helper. This repo does not provide a working updater.
4. With approval, select the exact ZIP for an application-only update. Require the updater to verify the uploaded image in the spare slot before activation. Keep the pendant close and powered until the update completes. Check the reported revision and confirmed active image before reconnecting Cue.
5. To restore stock, repeat the checks and approval for the stock ZIP. To return to Cue’s verified gestures, use the archived `gest9` ZIP instead. If the device cannot connect, has a pending update or runs a higher numeric version, stop. Do not force a downgrade, wipe storage, reset pairings or write the power control characteristic.
