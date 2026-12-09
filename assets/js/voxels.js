// The home page hero: a small voxel sculpture that turns slowly and
// rebuilds itself every few seconds, cube by cube, into the next
// shape: the V of Voxell, a sphere, MotionGfx's bars, a torus and a
// stepped pyramid. Plain Canvas 2D, no libraries, drawn flat on the
// page with no frame.
//
// Loaded by the kit's demo-bootstrap.js through the hero's
// `data-demo-src`, once per page load. Tola's SPA navigation swaps the
// page body without re-running modules, so `mount` runs again on each
// `tola:navigate` and picks up a fresh canvas when the home page comes
// back.

// Seconds a shape stands before it rebuilds, and how long a rebuild
// takes from the first cube's start to the last cube's landing.
const HOLD = 2.4;
const MORPH = 1.8;
// The share of MORPH over which cube starts are spread, bottom first.
const SPREAD = 0.6;
// How far the camera looks down, and how fast the sculpture turns.
const PITCH = 0.56;
const SPIN = 0.32;
// A cube's size against its cell, so the grid reads as voxels.
const FILL = 0.9;

function rgb(hex) {
  const n = parseInt(hex.slice(1), 16);
  return [(n >> 16) & 255, (n >> 8) & 255, n & 255];
}

function mix(a, b, t) {
  return a.map((v, i) => v + (b[i] - v) * t);
}

function css(c) {
  return `rgb(${c.map(Math.round).join(", ")})`;
}

// Flat colours, low cubes to high: the accent rising into purple.
// Sides darken toward `shadow` by how far they turn from the light.
const THEMES = {
  dark: {
    ramp: ["#78dce8", "#ab9df2"].map(rgb),
    shadow: rgb("#19181a"),
    shade: 0.55,
  },
  light: {
    ramp: ["#2fb3c4", "#7f6be0"].map(rgb),
    shadow: rgb("#2d2a2e"),
    shade: 0.42,
  },
};

// ---- Shapes, as integer cells [x, y, z] with y up. ----

function voxelV() {
  const rows = [
    "XX.....XX",
    "XX.....XX",
    ".XX...XX.",
    ".XX...XX.",
    "..XX.XX..",
    "..XX.XX..",
    "...XXX...",
  ];
  const cells = [];
  rows.forEach((row, r) => {
    [...row].forEach((c, x) => {
      if (c !== "X") return;
      for (let z = 0; z < 2; z++) cells.push([x, rows.length - 1 - r, z]);
    });
  });
  return cells;
}

function sphere() {
  const cells = [];
  for (let x = -4; x <= 4; x++)
    for (let y = -4; y <= 4; y++)
      for (let z = -4; z <= 4; z++)
        if (x * x + y * y + z * z <= 3.6 * 3.6) cells.push([x, y, z]);
  return cells;
}

// MotionGfx's "It's Just Code" bars (js_motiongfx/src/demos/bars.rs),
// out of a 160 baseline, eight cubes at the tallest.
function bars() {
  const heights = [60, 110, 40, 130, 80, 150, 100, 55, 120, 70];
  const cells = [];
  heights.forEach((h, x) => {
    const n = Math.max(1, Math.round((h / 160) * 8));
    for (let y = 0; y < n; y++)
      for (let z = 0; z < 2; z++) cells.push([x, y, z]);
  });
  return cells;
}

function torus() {
  const cells = [];
  // Three layers: a full ring in the middle, narrower ones above
  // and below.
  const R = 3.6;
  const r = 1.3;
  for (let x = -5; x <= 5; x++)
    for (let y = -1; y <= 1; y++)
      for (let z = -5; z <= 5; z++) {
        const q = Math.hypot(x, z) - R;
        if (q * q + y * y <= r * r) cells.push([x, y, z]);
      }
  return cells;
}

function pyramid() {
  const cells = [];
  for (let y = 0; y < 4; y++) {
    const half = 3 - y;
    for (let x = -half; x <= half; x++)
      for (let z = -half; z <= half; z++) cells.push([x, y, z]);
  }
  return cells;
}

// Centres a shape on the origin and sorts it bottom up, then outward,
// so a rebuild lays the lowest cubes first.
function prepare(cells) {
  const lo = [0, 1, 2].map((k) => Math.min(...cells.map((c) => c[k])));
  const hi = [0, 1, 2].map((k) => Math.max(...cells.map((c) => c[k])));
  const mid = lo.map((l, k) => (l + hi[k]) / 2);
  return cells
    .map((c) => c.map((v, k) => v - mid[k]))
    .sort((a, b) => a[1] - b[1] || Math.hypot(a[0], a[2]) - Math.hypot(b[0], b[2]));
}

const SHAPES = [voxelV, sphere, bars, torus, pyramid].map((f) => prepare(f()));
const COUNT = Math.max(...SHAPES.map((s) => s.length));

// Where each of the COUNT cubes sits in `shape`: one per cell, and the
// spare ones shrunk to nothing inside a cell that is used.
function targets(shape) {
  return Array.from({ length: COUNT }, (_, i) =>
    i < shape.length
      ? [...shape[i], 1]
      : [...shape[(i * 7) % shape.length], 0],
  );
}

const ease = (t) => (t < 0.5 ? 4 * t * t * t : 1 - (-2 * t + 2) ** 3 / 2);
const clamp = (t) => Math.min(1, Math.max(0, t));

const reduced = window.matchMedia("(prefers-reduced-motion: reduce)");

function mount(canvas) {
  if (canvas.dataset.mounted) return;
  canvas.dataset.mounted = "true";

  const ctx = canvas.getContext("2d");
  let width = 0;
  let height = 0;
  let visible = true;
  let last = performance.now();
  let time = 0;
  let frame = 0;

  let shape = 0;
  let from = targets(SHAPES[0]);
  let to = from;
  let morphStart = -Infinity;
  let holdStart = 0;
  const cubes = from.map((c) => [...c]);

  const pointer = { on: false, x: 0, spin: 0 };

  function resize() {
    const dpr = Math.min(window.devicePixelRatio || 1, 2);
    width = canvas.clientWidth;
    height = canvas.clientHeight;
    canvas.width = Math.round(width * dpr);
    canvas.height = Math.round(height * dpr);
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
  }

  // Moves every cube along its path for the current time.
  function step() {
    const span = MORPH * (1 - SPREAD);
    for (let i = 0; i < COUNT; i++) {
      const delay = (i / (COUNT - 1)) * SPREAD * MORPH;
      const t = ease(clamp((time - morphStart - delay) / span));
      const a = from[i];
      const b = to[i];
      const c = cubes[i];
      for (let k = 0; k < 4; k++) c[k] = a[k] + (b[k] - a[k]) * t;
      // A cube that travels hops a little on its way.
      const far = Math.hypot(b[0] - a[0], b[1] - a[1], b[2] - a[2]);
      c[1] += Math.sin(Math.PI * t) * Math.min(2.5, far * 0.35);
    }
  }

  function advance() {
    if (reduced.matches) return;
    if (time - holdStart < HOLD + MORPH) return;
    from = cubes.map((c) => [...c]);
    shape = (shape + 1) % SHAPES.length;
    to = targets(SHAPES[shape]);
    morphStart = time;
    holdStart = time;
  }

  function draw() {
    const light = document.documentElement.dataset.theme === "light";
    const { ramp, shadow, shade } = light ? THEMES.light : THEMES.dark;
    ctx.clearRect(0, 0, width, height);
    if (!width || !height) return;

    const angle = (reduced.matches ? 0.65 : time * SPIN) + pointer.spin;
    const sin = Math.sin(angle);
    const cos = Math.cos(angle);
    const sp = Math.sin(PITCH);
    const cp = Math.cos(PITCH);
    const unit = Math.min(width, height) / 14;
    const cx = width / 2;
    const cy = height / 2;

    const project = (x, y, z) => {
      const x1 = x * cos - z * sin;
      const z1 = x * sin + z * cos;
      return [cx + x1 * unit, cy + (-y * cp + z1 * sp) * unit];
    };

    // Back to front: farthest cube centres first.
    const order = [];
    for (let i = 0; i < COUNT; i++) {
      const c = cubes[i];
      if (c[3] < 0.02) continue;
      const z1 = c[0] * sin + c[2] * cos;
      order.push([z1 * cp + c[1] * sp, i]);
    }
    order.sort((a, b) => a[0] - b[0]);

    // Each side face, as its normal and its four corners on a unit cube.
    const sides = [
      [1, 0, [[1, 1, -1], [1, 1, 1], [1, -1, 1], [1, -1, -1]]],
      [-1, 0, [[-1, 1, 1], [-1, 1, -1], [-1, -1, -1], [-1, -1, 1]]],
      [0, 1, [[1, 1, 1], [-1, 1, 1], [-1, -1, 1], [1, -1, 1]]],
      [0, -1, [[-1, 1, -1], [1, 1, -1], [1, -1, -1], [-1, -1, -1]]],
    ];

    for (const [, i] of order) {
      const [x, y, z, s] = cubes[i];
      const h = (FILL * s) / 2;
      const colour = mix(ramp[0], ramp[1], clamp((y + 4) / 8));
      const face = (corners, fill) => {
        ctx.fillStyle = fill;
        ctx.beginPath();
        corners.forEach(([dx, dy, dz], n) => {
          const [px, py] = project(x + dx * h, y + dy * h, z + dz * h);
          if (n) ctx.lineTo(px, py);
          else ctx.moveTo(px, py);
        });
        ctx.closePath();
        ctx.fill();
      };

      for (const [nx, nz, corners] of sides) {
        // Only the sides turned toward the camera show.
        if (nx * sin + nz * cos <= 0) continue;
        // The light comes from the left: sides turned right are darker.
        const toward = nx * cos - nz * sin;
        face(corners, css(mix(colour, shadow, shade * (0.45 + 0.35 * toward))));
      }
      face(
        [[1, 1, 1], [1, 1, -1], [-1, 1, -1], [-1, 1, 1]],
        css(colour),
      );
    }
  }

  function tick(now) {
    frame = 0;
    if (!canvas.isConnected) return stop();
    const dt = Math.min(0.05, (now - last) / 1000);
    last = now;
    if (!reduced.matches) time += dt;
    // The pointer turns the sculpture a little, and lets go slowly.
    const goal = pointer.on ? pointer.x * 1.1 : 0;
    pointer.spin += (goal - pointer.spin) * Math.min(1, dt * 3);
    advance();
    step();
    draw();
    if (visible && !document.hidden && !reduced.matches) {
      frame = requestAnimationFrame(tick);
    }
  }

  function start() {
    if (frame) return;
    last = performance.now();
    frame = requestAnimationFrame(tick);
  }

  function stop() {
    if (frame) cancelAnimationFrame(frame);
    frame = 0;
    observer.disconnect();
    themeWatch.disconnect();
    sizeWatch.disconnect();
    document.removeEventListener("visibilitychange", start);
  }

  const observer = new IntersectionObserver((entries) => {
    visible = entries.some((e) => e.isIntersecting);
    if (visible) start();
  });
  observer.observe(canvas);

  const area = canvas.closest(".hero") ?? canvas.parentElement;
  area.addEventListener("pointermove", (event) => {
    const rect = canvas.getBoundingClientRect();
    pointer.x = (event.clientX - rect.left) / rect.width - 0.5;
    pointer.on = true;
    if (reduced.matches) start();
  });
  area.addEventListener("pointerleave", () => {
    pointer.on = false;
  });

  document.addEventListener("visibilitychange", start);
  // The theme toggle repaints a paused sculpture too.
  const themeWatch = new MutationObserver(draw);
  themeWatch.observe(document.documentElement, {
    attributes: true,
    attributeFilter: ["data-theme"],
  });

  // Sized from the canvas itself, not the window, so a layout that
  // settles after the script runs (late CSS, fonts) still fits.
  const sizeWatch = new ResizeObserver(() => {
    resize();
    step();
    draw();
    start();
  });
  sizeWatch.observe(canvas);
}

function mountAll() {
  document.querySelectorAll("canvas.voxel-field").forEach(mount);
}

mountAll();
document.addEventListener("tola:navigate", mountAll);
