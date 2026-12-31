<img src="docs/omi.svg" align="right" width="92" alt="Omi pendant">

# Cue for Omi CV1

If I’m going to wear a microphone all day, I want to know who can control it. And when I turn it off, I want to feel it stop.

## Why we changed the firmware

**Who can send commands?** The [stock 3.0.26 firmware](https://github.com/BasedHardware/omi/blob/Omi_CV1_v3.0.26/omi/firmware/omi/src/lib/core/storage.c) allowed a connected device to send commands to the memory card over an unencrypted Bluetooth connection. We wanted pairing to be a choice you make with the pendant in your hand.

In our [custom source](source/omi/src/lib/core/transport.c), three taps give a new device 90 seconds to pair. [Storage commands](source/omi/src/lib/core/storage.c) now require an encrypted Bluetooth connection. That protects the connection. It doesn’t encrypt recordings on the card or verify the identity of a new device during pairing.

**How do I stop recording?** The [stock button](https://github.com/BasedHardware/omi/blob/Omi_CV1_v3.0.26/omi/firmware/omi/src/lib/core/button.c) could shut down the whole pendant with a three-second hold. What I wanted was to stop recording and leave the pendant on, even with my phone miles away.

So we made a single tap start or stop recording on the pendant itself. A short buzz means it started. A long buzz means it stopped. Four taps turn the pendant off.

That freed up the long press for dictation. **Hold to dictate. Tap to record.**

## At your desk

Put the cursor in a draft on your Mac. Hold the button, say “I’ll be there in ten minutes,” and let go. The pendant sends your voice to [Cue](https://cue.saibolla.com), which transcribes it on your Mac and puts the text in the draft. If the app won’t let Cue paste, press Command-V.

## Away from your desk

Say you have an idea on the walk home. Tap once, say it out loud, then tap again. The recording stays on the pendant’s memory card until you get back.

When you’re back at your Mac, leave the pendant idle with recording off. Cue copies the audio and transcribes it. Double-tap to open Inbox. You can play the recording from there, even if Cue missed a word.

<img src="docs/mac-devices.webp" width="840" alt="Cue’s Devices screen on Mac showing the connected Omi pendant and button guide">

## Pair it with your Mac

Disconnect the pendant from your phone first. Omi connects to one device at a time. In Cue, open **Devices → Omi pendant**. Tap three times, then choose **Pair Omi** while the light blinks white. Avoid holding the button during pairing. A long hold can clear saved pairings.

| Button | What happens |
| --- | --- |
| Hold and release | Dictate into the active app on your Mac |
| One tap | Start or stop a recording on the pendant |
| Two taps | Open Inbox on the connected Mac |
| Three taps | Start pairing |
| Four taps | Turn off the pendant |

## Which version?

**[3.0.26+gest9](images/Omi_CV1_OTA_v3.0.26+gest9.zip)** is the last build we tested on the pendant. This is an independent modification of [Omi’s CV1 firmware](https://github.com/BasedHardware/omi/releases/tag/Omi_CV1_v3.0.26). The button changes run on the pendant. Dictation, transcription and Inbox require Cue on the Mac.

We saved the `gest9` package, but we don’t have its exact source. The [13 changed files](source/omi/) are from a later experiment. We haven’t verified `gest11` on a pendant. The [archive](archive/) explains what we kept.

Read the [build and recovery guide](BUILD.md) before installing anything. The packages are for **Omi CV1 only**. Verify your recordings are safe first. This repository has no working installer.

To check the packages and Bluetooth code without connecting a pendant:

```sh
python3 verify.py
python3 tests/check_cv1_mtu.py source/omi/src/lib/core/transport.c
```

The pendant illustration and Mac screenshot come from [Cue’s website](https://cue.saibolla.com). See [Omi’s license](LICENSE.omi) for the upstream code.
