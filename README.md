<img src="docs/omi.svg" align="right" width="92" alt="Omi pendant">

# Omi Firmware

Custom firmware for the Omi CV1 pendant. This is an independent project based on [Based Hardware’s firmware](https://github.com/BasedHardware/omi/tree/Omi_CV1_v3.0.26/omi/firmware).

There’s a button on the Omi. Why do I need my phone to stop a recording?

That was one of the things that bothered me about the pendant. I could [hold the button for three seconds](https://github.com/BasedHardware/omi/blob/Omi_CV1_v3.0.26/omi/firmware/omi/src/lib/core/button.c) and turn the whole thing off. But say I’m halfway through a conversation and someone asks me to stop recording. I just want to tap the button and know it’s off.

The other thing bothered me more. Looking through [Omi’s code for version 3.0.26](https://github.com/BasedHardware/omi/blob/Omi_CV1_v3.0.26/omi/firmware/omi/src/lib/core/storage.c), we found that a connected device could send commands to the memory card over Bluetooth without encrypting the connection. That’s the same card that holds my conversations.

## What else can one button do?

Omi already knew the difference between one tap and two. It told the connected app which one you’d done. But if I’d left my phone at home, there was no app around to do anything with that information.

So we taught the pendant to handle recording and pairing on its own. We also added three and four taps, which freed up the long press for dictation.

| Button | [Original Omi 3.0.26](https://github.com/BasedHardware/omi/blob/Omi_CV1_v3.0.26/omi/firmware/omi/src/lib/core/button.c) | [Our version](source/omi/src/lib/core/button.c) |
| --- | --- | --- |
| One tap | Tells the connected app | Starts or stops recording, even offline |
| Two taps | Tells the connected app | Cue opens Inbox on your Mac |
| Three taps | No separate action | Opens pairing for 90 seconds |
| Four taps | No separate action | Turns off the pendant |
| Hold | Turns off the pendant after three seconds | Dictates into your Mac until you let go |

## One tap to record. One tap to stop.

A short buzz means you’re recording. A longer one means you’ve stopped. The difference matters because the pendant is usually hanging around your neck, where you can’t see the light. This works even if you leave your phone at home.

When you’re back at your Mac, leave the pendant idle with recording off. [Cue](https://cue.saibolla.com) copies the recording and transcribes it on your Mac. Double-tap the pendant to open Inbox and listen back.

If you want to turn the whole thing off, tap four times.

## Who gets to pair with it?

You have to [tap three times](source/omi/src/lib/core/transport.c) before a new device can pair. It gets 90 seconds. We also changed the [memory card controls](source/omi/src/lib/core/storage.c) to require an encrypted Bluetooth connection.

Two things worth knowing: the pendant can’t tell which new device you meant to pair during those 90 seconds, and the recordings on the card itself are still unencrypted.

## What do we do with the long press?

Well, there’s a microphone right there. Why not use it to dictate on the Mac?

Put your cursor in an email, hold the button, say “I’ll be there in ten minutes,” and let go. Cue puts those words in the email. If the app blocks the paste, press Command-V.

<img src="docs/mac-devices.webp" width="840" alt="Cue’s Devices screen on Mac showing the connected Omi pendant and button guide">

## Try it with Cue

Omi connects to one device at a time, so disconnect it from your phone first. In Cue on your Mac, open **Devices → Omi pendant**. Tap three times, then choose **Pair Omi** while the light blinks white.

**Don’t hold the button while the light is blinking white.** A long hold during pairing can clear your saved pairings.

## What’s running on my pendant?

**[3.0.26+gest9](images/Omi_CV1_OTA_v3.0.26+gest9.zip)** is the last version we tested on my pendant. We built it on top of [Omi’s CV1 firmware](https://github.com/BasedHardware/omi/releases/tag/Omi_CV1_v3.0.26). You can record with the pendant alone. You’ll need Cue on a Mac for dictation, transcripts and Inbox.

We kept the `gest9` package, but we don’t have the exact code we used to build it. The [code here](source/omi/), including the Bluetooth changes described above, comes from a later experiment. We haven’t tested `gest11` on a pendant. Here are the [earlier builds](images/) and [what we know about them](archive/).

Read the [build and recovery guide](BUILD.md) before installing anything. The packages are for **Omi CV1 only**. Verify your recordings are safe first. This repository has no working installer.

To check the packages and Bluetooth code without connecting a pendant:

```sh
python3 verify.py
python3 tests/check_cv1_mtu.py source/omi/src/lib/core/transport.c
```

## License

We use the [MIT License](LICENSE) for our code, as Omi does. The [microphone driver](source/omi/src/mic.c) remains under the [Apache License 2.0](docs/Apache-2.0.txt). Third-party components in the firmware packages retain their own licenses.

The pendant illustration and Mac screenshot come from [Cue’s website](https://cue.saibolla.com). The code license doesn’t cover the artwork or the Cue app.
