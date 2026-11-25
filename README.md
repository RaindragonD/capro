# CoPro website

The project page, a plain static site served by GitHub Pages from the root of `main`.

```text
index.html                          the page
style.css                           layout, the paper's p292 palette, animation
main.js                             benchmark cards, scroll reveal, in-view playback
videos/authored/<task>.mp4            an authored task's whole run
videos/benchmarks/<object>/demo.mp4   the HOT3D demonstration, timed by CoPro's progress
videos/benchmarks/<object>/copro.mp4  CoPro's realization on the Sharpa Wave hand
```

The benchmark videos are copied from the main repository's benchmark report,
`reports/output/benchmarks/videos/results/contact-process/hot3d-small/<object>/sharpa/realization/`
(`reference.mp4` and `rollout.mp4`). The demonstration there is drawn at the clip frames the
run is scored against, so the two play in step.

The authored videos are drawn from the main repository's solve stores with
`tools/video.py` (see `tools/README.md` there).

Preview locally:

```sh
python3 -m http.server 8002
```
