// Stagger the entrance of siblings that reveal together.
document.querySelectorAll(".grid, .bento").forEach((grid) =>
  [...grid.children].forEach((child, i) => child.style.setProperty("--i", i % 3)),
);
document.querySelectorAll(".hero .reveal").forEach((el, i) => el.style.setProperty("--i", i));

const reveal = new IntersectionObserver(
  (entries) =>
    entries.forEach((entry) => {
      if (!entry.isIntersecting) return;
      entry.target.classList.add("shown");
      reveal.unobserve(entry.target);
    }),
  { threshold: 0.15 },
);
document.querySelectorAll(".reveal").forEach((el) => reveal.observe(el));

// A video plays only while it is on screen.
const playback = new IntersectionObserver(
  (entries) =>
    entries.forEach((entry) =>
      entry.isIntersecting ? entry.target.play() : entry.target.pause(),
    ),
  { threshold: 0.4 },
);
document.querySelectorAll("video").forEach((video) => playback.observe(video));

