# Project videos

The loops for MotionGfx and Velyst, each a small headless Bevy app that
writes a PNG per frame (1920x1200, 60 fps):

```sh
cd motiongfx   # or velyst
cargo run -- frames
```

A card shows the loop from a frame worth looking at, which is also its
still: frame 192 for MotionGfx, 330 for Velyst. Put the frames in that
order (it's a loop), then, for the card:

```sh
ffmpeg -framerate 60 -i %05d.png -vf scale=1280:800 -c:v libx264 \
  -preset veryslow -crf 23 -pix_fmt yuv420p -movflags +faststart velyst.mp4
```
