## Running Raspberry PI4?

I've made a build script and a patch for running Aeolus as a standalone app on a Pi 4, but I haven't run it on a real Pi.

The repo already had a standalone target. The main gap was speed: on Linux it used no vector instructions at all, so I added NEON (ARM SIMD) versions of the audio math in simd.cpp.

To build, use 64-bit Raspberry Pi OS with desktop. Put build-rpi4.sh and aeolus-pi4-neon.patch in the same folder, then run:

bash
bash build-rpi4.sh

You can also download a prebuilt binary from the `aeolus-rpi4` artifact of the
**Build Aeolus for Raspberry Pi 4** workflow on GitHub Actions.

To run:

bash
./aeolus_plugin/build/Aeolus_artefacts/Release/Standalone/Aeolus

On first start, open Options → Audio/MIDI Settings, pick your sound device and tick your MIDI keyboard. Start with a 512-sample buffer. Lower it if the delay bothers you, and raise it if you hear crackles. A USB audio interface will sound much better than the Pi's headphone jack.

What I tested:

The new NEON routines give the same results as the original code under ARM emulation, within rounding.
The project's engine sources pass an ARM64 compile check.
The standalone app builds and starts on an x86 Linux machine with a virtual display.

Still unknown: whether the full ARM build links, how it sounds, and how many stops and notes a Pi 4 can handle before crackling. If it struggles, try fewer stops first, then turn the reverb all the way down.
