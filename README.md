# CoPro website

The project page, a plain static site served by GitHub Pages from the root of `main`.

```text
index.html                    the page: highlights, functional grasping, full runs
style.css                     layout, the paper's p292 palette, animation
main.js                       scroll reveal, in-view playback
scripts/encode.sh             cuts and encodes videos/ from raw_videos/
raw_videos/                   the recordings as taken (git-ignored)
videos/highlights/<task>.mp4  one hammering trial; a minute of marker spinning, its middle at 4x
                              with the recording's clock; screwing, its turning at 8x, zoomed
videos/grasping/<object>.mp4  functional grasps, 4:3
videos/full/<task>.mp4        the uncut recordings at real time
```

Re-encode after changing a recording or a cut (needs ffmpeg with libx264):

```sh
scripts/encode.sh
```

Preview locally:

```sh
python3 -m http.server 8002
```
