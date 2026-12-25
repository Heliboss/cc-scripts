# cc-scripts

Repository for my CC: Tweaked scripts.

## automining.lua

Mines down from `STARTING_Y` to `TARGET_Y` and starts branch mining in a square radius of `CHUNK_RADIUS` until bedrock level. Resurfaces every six branches or when it reaches the end of one layer to deposit items and refuel.

## videoplayer.lua

Plays videos converted using `scripts/video-converter.sh`. Capped at 20 FPS because `sleep(0.05)` is the shortest delay possible. Videos have 16 colors maximum due to limits imposed by CC: Tweaked.
