# cc-scripts

Repository for my CC: Tweaked scripts.

## automining.lua

Mines down from `STARTING_Y` to `TARGET_Y` and starts branch mining in a square radius of `CHUNK_RADIUS` until bedrock level. Resurfaces every six branches or when it reaches the end of one layer to deposit items and refuel.

## videoplayer.lua

Plays any video in the `bv2` file format. Convert videos to this format using `scripts/video-converter.sh`.

### Blit Video file format

A `bv2` file consists of a header, video data, and audio data. For video data, every byte can hold two pixels/blits due to the 16 color restriction of the mod. Audio data uses the `dfpwm` audio codec.

#### Header

- `byte 1-2`: File signature `25565`
- `byte 3`: Video width
- `byte 4`: Video height
- `byte 5`: Video FPS
- `byte 6-53`: Color palette
- `byte 54-56`: Total number of frame pairs in video data
