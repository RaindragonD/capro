// HOT3D objects with a CoPro result: videos/benchmarks/<id>/{demo,copro}.mp4.
const BENCHMARKS = [
  ["bottle_bbq", "BBQ bottle"],
  ["bowl", "Bowl"],
  ["can_tomato_sauce", "Tomato sauce can"],
  ["cellphone", "Cellphone"],
  ["dumbbell_5lb", "5 lb dumbbell"],
  ["food_waffles", "Waffles box"],
  ["mug_white", "White mug"],
  ["puzzle_toy", "Puzzle toy"],
  ["spoon_wooden", "Wooden spoon"],
];

const video = (src) =>
  `<video src="${src}" muted loop playsinline preload="metadata"></video>`;

document.getElementById("benchmark-grid").innerHTML = BENCHMARKS.map(
  ([id, name]) => `
  <figure class="card reveal">
    <div class="frame pair">
      <figure>${video(`videos/benchmarks/${id}/demo.mp4`)}<span>Demo</span></figure>
      <figure>${video(`videos/benchmarks/${id}/copro.mp4`)}<span>CoPro</span></figure>
    </div>
    <figcaption>${name}</figcaption>
  </figure>`,
).join("");

// Stagger the entrance of siblings that reveal together.
document.querySelectorAll(".grid").forEach((grid) =>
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

// A card's videos play only on screen, a pair's restarted together so they stay in step.
const playback = new IntersectionObserver(
  (entries) =>
    entries.forEach((entry) => {
      const videos = [...entry.target.querySelectorAll("video")];
      if (entry.isIntersecting) {
        videos.forEach((v) => { v.currentTime = 0; v.play(); });
      } else {
        videos.forEach((v) => v.pause());
      }
    }),
  { threshold: 0.4 },
);
document.querySelectorAll(".frame").forEach((frame) => playback.observe(frame));
