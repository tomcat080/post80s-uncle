# LineageOS 24.0 for the Fire HD 8 (2018, 8th gen, karnak)

**English** | [한국어](README.ko.md)

**Unofficial LineageOS 24.0 (Android 17)** for the Amazon Fire HD 8 2018 (8th generation, codename karnak). The builds are in the **Releases** of this repository. The older LineageOS 23.2 (Android 16) build is still there too.

These are experimental builds. They are tested on one tablet only.

## Status

| Works | Not tested |
|---|---|
| Display, touch | Dolby with wired headphones and Bluetooth audio |
| Wi-Fi (driver built from source from 24.0-20261210) | Bluetooth audio, keyboard and mouse with the Bluetooth driver built from source (24.0-20261210) |
| Bluetooth: turning on, pairing and audio (checked with a Bluetooth speaker; from 24.0-20261207) | |
| Bluetooth keyboard and mouse | |
| Front and rear camera, photos and video (rear camera declared to apps from 24.0-20261207) | |
| File transfer (MTP) and the other USB modes (from 24.0-20261207) | |
| Speaker sound, with the Fire OS Dolby tuning (Dolby Atmos, from 24.0-20261209) | |
| Wired headphones (from 24.0-20261208) | |
| Microphone (checked by recording a video) | |
| Accelerometer, light sensor | |
| Battery, USB charging | |
| Hardware video decoding (live streams checked in SOOP and Chzzk) | |
| OTA updates through the built-in Updater (from 24.0-20261206) | |
| Charging control: stop charging at a limit, the tablet then runs from the charger (from 24.0-20261210) | |
| Battery information: design capacity and maximum capacity (from 24.0-20261210; the maximum capacity is an estimate from the battery tables, not a measurement of wear) | |
| Google apps with MindTheGapps 17 arm, added by you (from 24.0-20261212); kept by updates in TWRP or through the Updater (from 24.0-20261213) | |

- Bluetooth, MTP and the rear camera, which testers reported on the 23.2 build, are fixed in 24.0-20261207, and wired headphones in 24.0-20261208. Bluetooth headsets that disconnected whenever playback paused are fixed in 24.0-20261209. See the release notes for the details.
- From 24.0-20261209 on, Dolby Atmos (Settings → Sound → Dolby Atmos) is on by default and gives the speaker the same Dolby tuning as Fire OS. Earlier builds had no Dolby processing, so their speaker was quieter. If you prefer the plain sound, turn Dolby off there.
- From 24.0-20261210 on, app windows use the hardware overlay again (they were composed on the GPU since the 23.2 build to avoid black flashes), which makes scrolling smoother. The Wi-Fi, Bluetooth and WMT kernel modules are built from source for this kernel instead of using the Fire OS ones.
- Google Play services are not included. You can install apps from F-Droid or Aurora Store.
- From 24.0-20261212 on, the kernel can read the EROFS images that MindTheGapps 17 uses for Google Play services, so you can add Google apps yourself. Use the **arm** package of MindTheGapps 17, not arm64 (this tablet's Android is 32-bit), and flash it in TWRP after the ROM, before the first boot or right after a data wipe. Checked on one tablet: Google Play services runs as a privileged system app and the Play Store works. With 1.5 GB of RAM, Google apps make the tablet slower and close background apps more often.
- From 24.0-20261213 on, updates keep Google apps. The LineageOS script that saves add-ons such as MindTheGapps during an update did not find the build version in this tablet's TWRP and skipped them, so earlier builds lost Google apps when they were updated. The script in the new zip does the work, so updating from 24.0-20261212 to 24.0-20261213 already keeps them. The same build also fixes Updater installs that failed after TWRP had been used, and connecting to Wi-Fi networks that offer the SHA256 variant of WPA2 (often with protected management frames required).

## Video resolution

- The hardware video decoder handles up to **1920x1088**.
- In the SOOP and Chzzk apps the decoder size is capped at 1080p, so streams that also offer 1440p still play on the hardware decoder.
- If you pick 1440p yourself, playback falls back to the software decoder and gets very slow (1 to 5 frames per second). **Pick 1080p or lower.** When you switch back to 1080p, the hardware decoder takes over again after about 10 seconds without leaving the stream.

## Before you install

- You need an **unlocked bootloader and TWRP**. Depending on the Fire OS version this needs a hardware step: open the case and short a test point (amonet). Follow the [karnak amonet unlock guide on XDA](https://xdaforums.com/t/unlock-root-twrp-unbrick-fire-hd-8-2018-karnak-amonet-3.3963496/). This repository has no unlock tools and no TWRP.
- Coming from Fire OS or another ROM, you **must wipe your data**. Copy important files to a PC first.
- These are unofficial builds signed with the AOSP test-keys. Use them at your own risk.

## Install

1. Boot into TWRP.
2. Coming from another ROM: in **Wipe → Advanced Wipe**, wipe Dalvik/ART Cache, Cache and Data.
3. Copy the ROM zip to the tablet and install it with **Install**. Or turn on **Advanced → ADB Sideload** and run `adb sideload lineage-24.0-<date>-UNOFFICIAL-karnak.zip` on the PC.
4. **Reboot → System**. The first boot takes a few minutes.

The ROM zip writes only the boot, system and vendor partitions. TWRP (recovery) stays.

## Update

Installing a newer ROM zip from this repository in TWRP keeps your data. After the install, wipe only Dalvik/ART Cache. You can also go from the 23.2 build of this repository to 24.0 and keep your data. From Android, `adb reboot recovery` takes you straight to TWRP.

## OTA updates

From the 24.0-20261206 build on, the built-in LineageOS **Updater** finds new releases of this repository and installs them on the tablet.

- In **Settings → System → Updater**, check for updates, download the new build and tap Install. The tablet reboots to TWRP, installs the zip by itself and starts again. In our test this took about 4 minutes from the reboot. Your data stays.
- The first build with OTA support (24.0-20261206) has to be installed once by hand in TWRP, as above. The Updater of older builds does not look at this repository.
- **Install local update** in the Updater menu installs a zip you downloaded yourself. Keep the screen on and stay in the Updater until it says "Update imported" (about 40 seconds in our test): if the screen turns off or you switch apps, the Updater cancels the import.
- The Updater reads the list in [`ota/karnak.json`](ota/karnak.json) in this repository. The list is updated with every new release.
- All builds are signed with the same keys (AOSP test-keys), so they install over each other without a data wipe.
- If TWRP stays on its main screen and does not start the install, go to **Install** and pick the zip in the `/data/lineageos_updates/` folder yourself.
- Keep the charger connected so the tablet does not turn off during the install.
- On 24.0-20261212 and earlier, the Updater can fail to start the install after TWRP has been used, because TWRP can leave the folder the Updater writes to (`/cache/recovery`) with a label Android does not accept. Then install the zip in TWRP by hand once. From 24.0-20261213 on, Android fixes that label at every boot.

## USB debugging

To use adb, tap Settings → About tablet → Build number seven times to turn on Developer options. Then turn on USB debugging in Developer options and tap Allow in the prompt on the screen.

## Source code

Each release comes with its GPL sources.

- `sources-*-karnak.zip`: the source changes in that build. There are `git format-patch` patches for each project, and `PROJECTS.tsv` lists the original repository and base commit of each one. The base is LineageOS 24.0 plus the karnak trees of the mt8163 organization on GitHub (device/amazon/karnak, kernel 4.9, vendor, hardware/amazon, lineage-23.2 branch).
- `kernel-amazon-karnak-*.tar.xz`: the full kernel source used for the build (from 24.0 on).
- `mt66xx-modules-src-*.tar.xz` (from 24.0-20261210): the source of the Wi-Fi, Bluetooth and WMT kernel modules in the vendor image, with the build commands.
- The other Amazon/MediaTek blobs in the vendor image are not built from these sources. Their GPL parts are on Amazon's Fire tablet source code page (Fire HD 8, 8th generation).

## Credits

- The LineageOS project.
- The [mt8163](https://github.com/mt8163) team and contributors (488315, bengris32, R0rt1z2 and others) for the karnak device, kernel, vendor and hardware trees this port is based on.
- k4y0z and xyz\` for amonet.
- The [amazon-oss](https://github.com/amazon-oss) project for publishing the MediaTek connectivity module sources (WMT, Wi-Fi, Bluetooth) that the Wi-Fi and Bluetooth drivers are built from.
- The AOSPA (Paranoid Android) project for the Dolby manager app (Apache-2.0).
- The testers on XDA for their reports.
