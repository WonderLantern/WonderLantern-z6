# Custom shutter sound requirements

[中文](声音要求.md) · [Installation and use](README.en.md)

| Field | Required value |
| --- | --- |
| WAV format | Little-endian RIFF/WAVE, uncompressed signed 16-bit integer PCM, format tag 1 |
| Sample rate and channels | 8,000 Hz, mono |
| Byte rate and block alignment | 16,000 bytes per second, 2 bytes |
| File structure | Standard 44-byte header with a 16-byte `fmt ` chunk immediately followed by `data` |
| PCM data | Non-empty, even byte count, up to 17,280 bytes or 8,640 samples |
| Duration and total file size | Up to 1.08 seconds and 17,324 bytes |

The RIFF and `data` lengths must match the actual file. Convert MP3, floating-point WAV, stereo and other sample rates before copying. Export without extra chunks such as `LIST`, `JUNK` or `bext`. Trim the sound to 1.08 seconds or shorter, including silence and fades.

Use the `SHUTTER` folder at the card root and name the files `1.WAV` through `15.WAV`, such as `SHUTTER/3.WAV`. The list always shows slots 1–15. Slots can be left empty. Use numbers without leading zeros. When supplied, examples 1–4 are a cat, a film-camera shutter, a bird and a leaf shutter.

For bursts, try a sound of 0.10–0.20 seconds. Put the recognizable part near the start, trim leading silence and use short fades. Each shot restarts playback, so you may hear only the start of a longer sound. Avoid clipping in the source. Start previewing at 0 dB, then adjust the in-camera volume to taste.

After replacing a WAV, confirm its slot in Sound selection. A successful load previews once and keeps the list open. If you hear no sound or still hear the previous sound, check the filename, format and duration. At startup, the camera uses the built-in sound if it cannot load a usable file.
