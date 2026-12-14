# Wonder Lantern · Nikon Z6 Chinese and English Development Preview

[中文](README.md) · [Sound requirements](SOUND_SPEC.en.md) · [SHA-256](SHA256.txt)

For the **first-generation Nikon Z6, based on C 3.80**. Both editions include custom shutter sound, extended exposure, custom framing guides, and rear display battery level. The optional 5 GHz module is available in the Chinese edition.

## Choose a package

| Folder | Main firmware SHA-256 prefix | Contents |
| --- | --- | --- |
| [cn/](cn/) | `e05ef59c` | Chinese menus, four user modules, and optional `WiFi5G.BIN` |
| [en/](en/) | `1e4e572e` | English menus and four user modules. Uses the camera's original wireless behavior. |
| [SHUTTER/](SHUTTER/) | | Shared example sounds for slots 1–4 |

## Installation and updates

1. Turn the camera off and back up your photos, firmware set, modules, sounds, and settings. Keep `SHUTTER/`, `ShuttersoundMEM.SEL`, `SlowshutterMEM.sel`, and `GridMEM.SEL`.
2. Choose [cn/](cn/) or [en/](en/). Copy that folder's `EG162080.BIN` and the desired module files directly to the card root. The four user modules are `Shuttersound.bin`, `Slowshutter.bin`, `Grid.BIN`, and `BATDISP.BIN`. Keep a single firmware update file on the card and verify the copies using [SHA256.txt](SHA256.txt). Copy the sound examples only if needed, backing up any files with the same names first.
3. For a first installation or when changing main firmware, use a sufficiently charged battery and select **Setup → Firmware version**. Proceed once the camera recognizes the update. Follow the camera prompts and keep power and the card in place while it updates. Restart and wait for card access to finish. If that edition's main firmware is already installed, replace its module files while the camera is off, then restart.
4. When switching complete editions, use the target folder's matched main firmware and modules. When switching to English, turn the camera off and remove `WiFi5G.BIN` from the card root before updating. The four functions work without CardIO. Leave `CardIO.bin`, `CARDIOBK.BIN`, and `Z6S10006.BIN` off the card for this package.

## Using the features

- **Shutter sound**. In **Setup → Shutter sound**, select one of 15 sounds or seven volume levels from −4 to +8 dB. Press OK or Right to confirm and preview. Confirm the same slot again to reload a replacement WAV. Each shot in a burst restarts playback.
- **Extended exposure and countdown**. Enable this feature in Setup to use exposure times up to 900 seconds and a top LCD countdown. The setting is saved to the card.
- **Custom Grid**. The list starts with Rule of Thirds, Mix X, Circle, and 3x3 X, followed by 21:9, 65:25, 4:3, 2.35:1, and two empty slots. The updated module uses consistent line widths on LCD and EVF and preserves the saved guide when the list order changes. Crop and Mask supports selected photo live view modes and writes reversible crop metadata to supported FX 14-bit NEF files.
- **Rear display battery level**. The rear live view battery icon shows a value from 0 to 100. The top LCD retains its factory display.

## Validation

The Chinese optional Wi‑Fi module and four-feature combination passed offline startup and QEMU checks. Physical 5 GHz connectivity and throughput for this module remain unverified. The English set passed 16 offline startup combinations. The updated English framing guide display still awaits camera verification. The Bluetooth recovery and English shutter sound user reports relate to `1e4e572e`, with the installed version unverified independently.


