<img src="docs/omi.svg" align="right" width="92" alt="Omi pendant">

# Cue for Omi CV1

If I’m replying to an email, I want my words to show up where the cursor is. If I have an idea on the walk home, I want to find it later.

We wanted to do both with the one button on the Omi pendant, without opening an app to switch modes. **Hold it to dictate. Tap it to record.**

## At your desk

Put the cursor in a draft on your Mac. Hold the button, say “I’ll be there in ten minutes,” and let go. The pendant sends your voice to [Cue](https://cue.saibolla.com), which transcribes it on your Mac and puts the text in the draft. If the app won’t let Cue paste, press Command-V.

## Away from your desk

Tap once. A short buzz means the pendant is recording to its own memory card. Tap again to stop. You’ll feel a longer buzz. You can leave your phone at home.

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
