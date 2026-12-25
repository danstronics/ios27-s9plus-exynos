# What was checked

25 December 2026, for this release.

## Checked

- **Clean kernel build.** The patches were applied to fresh clones of the public Scion repositories, and `scripts/build-kernel.sh` built the kernel on an Apple silicon Mac with Xcode 27.2. The build step took about 10 minutes.
- **Comparison with the test phone.** The clean kernel has every symbol of the kernel running on the phone, plus one: `power_save`. It comes from the Wi-Fi driver, which the clean build makes from newer Scion sources.
- **System libraries and looksmgr** build from the source in this repository.
- **The `99-zs9plus.sh` root step** was applied to a copy of an iOS 27.2.1 S9+ root, run a second time, then undone. After the undo, the changed parts of the shared cache and `VirtualAudio` were back to their original contents.
- **Boot line.** With this root's libraries it fits the 607-byte limit.
- **looksmgr on the phone.** Installed as an IPA under another bundle identifier, its resolution setting was changed and the phone restarted at 828 × 1702.
- **Double tap to wake on the phone.** Quick simulated taps woke the screen and slow ones did not.

## Not checked

- **The clean-built kernel has not been booted.** The phone runs the same source changes with the older Wi-Fi driver build.
- **A complete install from this repository, from the restore image to a working phone, has not been done.** The test phone was updated piece by piece.
- looksmgr as a built-in app in `/Applications` has not been seen on a phone.
- The exact boot line in this release has not been booted. It leaves out the test phone's CPU undervolt and sets `stargpu_mv=950`.
- Only one phone was used.
- Frame times were measured at 1170 × 2406, not at the default 828 × 1702.
