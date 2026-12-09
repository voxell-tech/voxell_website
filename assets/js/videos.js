// The project cards' clips (components/visuals.typ's `media`). Each
// one plays only while it is on screen, and never for people who ask
// for less motion or less data. A clip is `preload="none"`, so it
// costs nothing until it first plays, and it stays hidden over its
// still until it is playing (`.is-playing`).

(() => {
  const clips = document.querySelectorAll("video[data-clip]");
  if (!clips.length || !("IntersectionObserver" in window)) return;

  const still = matchMedia("(prefers-reduced-motion: reduce)");
  const saveData = navigator.connection?.saveData === true;
  const onScreen = new Set();

  const update = (video) => {
    if (onScreen.has(video) && !still.matches && !saveData && !document.hidden) {
      video.play().catch(() => {});
    } else {
      video.pause();
    }
  };
  const updateAll = () => clips.forEach(update);

  const watcher = new IntersectionObserver(
    (entries) => {
      for (const { target, isIntersecting } of entries) {
        if (isIntersecting) onScreen.add(target);
        else onScreen.delete(target);
        update(target);
      }
    },
    { threshold: 0.35 },
  );
  clips.forEach((video) => {
    video.addEventListener("playing", () => video.classList.add("is-playing"), {
      once: true,
    });
    watcher.observe(video);
  });

  still.addEventListener("change", updateAll);
  document.addEventListener("visibilitychange", updateAll);
})();
