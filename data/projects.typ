// Voxell's projects. The home page picks its apps and libraries by id;
// the rest are kept for when the site lists every project again.
//
// `image` is under assets/images/projects/, cropped to its tile from
// `focus` (a CSS object-position, "top" when unset). `video` names a
// silent loop under assets/videos/ (`<video>.mp4`, 16:10) that plays
// over the image once the card is on screen; the image is its poster.
// `logo` is the project's own mark under assets/images/logos/, shown
// beside its name, with `logo-light` for the light theme when the mark
// needs one. `stars` is a snapshot from GitHub, shown until assets/js/stars.js
// fetches live counts. A project whose source isn't public has
// `repo: none` and no `stars`.

#let projects = (
  (
    id: "motiongfx",
    title: "MotionGfx",
    repo: "voxell-tech/motiongfx",
    site: "https://motiongfx.voxell.dev",
    blurb: "Motion graphics in plain Rust, on any renderer.",
    tags: ("Rust", "Animation"),
    // A field of cubes popping in, rippling, and rewinding
    // (scripts/videos/motiongfx).
    image: "motiongfx.webp",
    video: "motiongfx",
    // MotionGfx's mark (motiongfx/assets/logo/): cyan fading to the ink,
    // white on dark and black on light.
    logo: "motiongfx.svg",
    logo-light: "motiongfx-light.svg",
    stars: 408,
  ),
  (
    id: "fynix",
    title: "Fynix",
    repo: "voxell-tech/fynix",
    site: "https://fynix.voxell.dev",
    blurb: "A reactive view tree, styled like a Typst document.",
    tags: ("Rust", "UI"),
    // A reel of apps built with it: Hamlet, Moxie and Orygami.
    image: "fynix.webp",
    video: "fynix",
    logo: "fynix.svg",
    logo-light: "fynix-light.svg",
    stars: 18,
  ),
  (
    id: "velyst",
    title: "Velyst",
    repo: "voxell-tech/velyst",
    site: "https://velyst.voxell.dev",
    blurb: "Interactive Typst content in Bevy, drawn with Vello.",
    tags: ("Rust", "Bevy", "Typst"),
    // A Fourier series, typeset and plotted as it grows
    // (scripts/videos/velyst).
    image: "velyst.webp",
    video: "velyst",
    logo: "velyst.svg",
    stars: 273,
  ),
  (
    id: "hamlet",
    title: "Hamlet",
    repo: "voxell-tech/hamlet",
    site: "https://hamlet.gg",
    blurb: "Lead teams of AI agents, as robots in a small 3D world.",
    tags: ("Rust", "Bevy", "AI"),
    // An orbit over the realm.
    image: "hamlet.webp",
    video: "hamlet",
    // Hamlet's mark (hamlet/brand/mark/), without its wordmark.
    logo: "hamlet.svg",
    logo-light: "hamlet-light.svg",
    stars: 8,
  ),
  (
    id: "orygami",
    title: "Orygami",
    repo: none,
    site: "https://orygami.tech",
    blurb: "A canvas you talk to: say what you want to see, and it draws it.",
    tags: ("Rust", "Bevy", "AI"),
    // A turbofan drawn station by station (orygami.tech's hero).
    image: "orygami.webp",
    video: "orygami",
    // Orygami's mark (orygami-landing/brand/), in cyan and purple on
    // dark and deeper ones on light.
    logo: "orygami.svg",
    logo-light: "orygami-light.svg",
  ),
  (
    id: "moxie",
    title: "Moxie",
    repo: "voxell-tech/moxie",
    site: none,
    blurb: "LEGO for animation: a visual editor for MotionGfx.",
    tags: ("Rust", "Bevy", "Editor"),
    image: "moxie.webp",
    stars: 18,
  ),
  (
    id: "xad",
    title: "Xad",
    repo: "voxell-tech/xad",
    site: none,
    blurb: "An implicit precision modeling engine.",
    tags: ("Rust", "CAD"),
    image: "xad.webp",
    focus: "center",
    stars: 11,
  ),
  (
    id: "cornix",
    title: "Cornix",
    repo: "voxell-tech/cornix",
    site: none,
    blurb: "Matter over Thread, with Bevy ECS.",
    tags: ("Rust", "IoT"),
    image: none,
    stars: 1,
  ),
)
