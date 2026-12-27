# cc-scripts

Repository for my CC: Tweaked scripts.

## automining.lua

Mines down from `STARTING_Y` to `TARGET_Y` and starts branch mining in a square radius of `CHUNK_RADIUS` until bedrock level. Resurfaces every six branches or when it reaches the end of one layer to deposit items and refuel.

## videoplayer.lua

Plays any video in the `bv2` file format. Convert videos to this format using `scripts/video-converter.sh`.

### Blit Video file format

A `bv2` file consists of a header, video data, and audio data. For video data, every byte holds two pixels/blits, each hexadecimal digit corresponding to one of 16 colors. The converter may drop the last frame to make the video divisible by the size of two frames. Audio data uses `dfpwm`, an audio codec which the mod ships a decoding/encoding library for.

#### Header

- `byte 1-3`: File signature `bv2`
- `byte 4-5`: Video width
- `byte 6-7`: Video height
- `byte 8`: Video FPS
- `byte 9-56`: Color palette
- `byte 56-59`: Total number of frame pairs in video data
