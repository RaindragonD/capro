# CoPro website

The project page, a plain static site served by GitHub Pages from the root of `main`.

```text
index.html                         the page: highlights, functional grasping
style.css                          layout, the paper's p292 palette, animation
main.js                            AV1 or H.264 sources, scroll reveal, in-view playback
scripts/encode.sh [part]           cuts and encodes videos/ (or those whose path has part)
raw_videos/                        the recordings as taken (HDR, git-ignored)
videos/highlights/<task>{.av1,}.mp4  the hammering trials, 8x after 25 s, counted; a minute of marker spinning,
                                   its middle at 4x with the recording's clock; screwing,
                                   16x after 30 s, with a 2x inset on the screw
videos/grasping/<object>{.av1,}.mp4  functional grasps, 4:3
```

Each video is AV1 (`.av1.mp4`), served where the browser decodes it, and H.264 (`.mp4`)
for the rest. The HDR recordings are converted to SDR BT.709.

Re-encode after changing a recording or a cut (needs ffmpeg with zimg, libx264 and libaom; about 15 minutes):

```sh
scripts/encode.sh
```

Preview locally:

```sh
python3 -m http.server 8002
```
