# cc-scripts

Repository for my CC: Tweaked scripts.

## automining.lua

Mines down from `STARTING_Y` to `TARGET_Y` and starts branch mining in a square radius of `CHUNK_RADIUS` until bedrock level. Resurfaces every six branches or when it reaches the end of one layer to deposit items and refuel.

## videoplayer.lua

Plays any video in the `bv2` file format. Convert videos to this format using `scripts/video-converter.sh`.

### Blit Video file format

A `bv2` file consists of a header, video data, and audio data. For video data, every byte holds two pixels/blits. Audio data uses the `dfpwm` audio codec.

#### Header

- `byte 1-2`: File signature `25565`
- `byte 3`: Video width
- `byte 4`: Video height
- `byte 5-52`: Color palette
- `byte 53-55`: Total number of frame pairs in video data

#### Limitations

- Capped at 20 FPS since the mod seems to dislike delays shorter than `sleep(0.05)`.
- Videos have 16 colors maximum (intentional restriction imposed by mod author).
