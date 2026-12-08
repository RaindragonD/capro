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

// Players: a speaker button (one video sounds at a time) and a progress bar that seeks.
const ICON = {
  off: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M11 5 6 9H2v6h4l5 4z"/><path d="m23 9-6 6M17 9l6 6"/></svg>',
  on: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M11 5 6 9H2v6h4l5 4z"/><path d="M15.5 8.5a5 5 0 0 1 0 7M19 5a10 10 0 0 1 0 14"/></svg>',
};
const players = [...document.querySelectorAll(".player")];

const setSound = (player, on) => {
  const video = player.querySelector("video");
  const button = player.querySelector(".sound");
  video.muted = !on;
  button.classList.toggle("on", on);
  button.innerHTML = on ? ICON.on : ICON.off;
  button.setAttribute("aria-label", on ? "Mute" : "Sound on");
};

players.forEach((player) => {
  const video = player.querySelector("video");
  player.insertAdjacentHTML(
    "beforeend",
    '<button class="sound"></button><div class="progress"><div class="track"><div class="bar"></div></div></div>',
  );
  setSound(player, false);
  player.querySelector(".sound").addEventListener("click", () => {
    const on = video.muted;
    if (on) players.forEach((other) => setSound(other, false));
    setSound(player, on);
  });
  player.querySelector(".progress").addEventListener("click", (event) => {
    const box = event.currentTarget.getBoundingClientRect();
    video.currentTime = ((event.clientX - box.left) / box.width) * video.duration;
  });
});

const tick = () => {
  players.forEach((player) => {
    const video = player.querySelector("video");
    if (video.duration) {
      player.querySelector(".bar").style.transform = `scaleX(${video.currentTime / video.duration})`;
    }
  });
  requestAnimationFrame(tick);
};
requestAnimationFrame(tick);
