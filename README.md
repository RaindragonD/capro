# CoPro website

The project page, a plain static site served by GitHub Pages from the root of `main`.

```text
index.html                          the page
style.css                           layout, the paper's p292 palette, animation
main.js                             benchmark cards, scroll reveal, in-view playback
videos/benchmarks/<object>/demo.mp4   the HOT3D demonstration
videos/benchmarks/<object>/copro.mp4  CoPro's realization on the Sharpa Wave hand
```

The benchmark videos are copied from the main repository's
`reports/output/benchmarks/videos/` (`hot3d-small/<object>/reference.mp4` and
`results/contact-process/hot3d-small/<object>/sharpa/realization.mp4`).

Preview locally:

```sh
python3 -m http.server 8002
```
