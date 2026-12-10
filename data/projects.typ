// Voxell's projects, in the order the site shows them. The projects
// page lists them all and the roadmaps take those with `roadmap`; the
// home page picks its four by id.
//
// `image` is under assets/images/projects/, cropped to its tile from
// `focus` (a CSS object-position, "top" when unset). `video` names a
// silent loop under assets/videos/ (`<video>.mp4`, 16:10) that plays
// over the image once the card is on screen; the image is its poster.
// `logo` is the project's own mark under assets/images/logos/, shown
// beside its name, with `logo-light` for the light theme when the mark
// needs one. `stars` is a snapshot from GitHub, shown until assets/js/stars.js
// fetches live counts.
// `roadmap` puts the project on /roadmaps/.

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
    roadmap: true,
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
    roadmap: true,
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
    roadmap: true,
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
    roadmap: true,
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
    roadmap: false,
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
    roadmap: true,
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
    roadmap: false,
  ),
)

// Small crates the projects above are built on. Not shown on the site
// for now: most live under nixonyh, not voxell-tech, so they aren't
// Voxell's yet. content/index.typ and content/projects/index.typ listed
// them, as `vis.crate-card(c)` cards.
#let foundations = (
  (
    id: "field_path",
    repo: "nixonyh/field_path",
    blurb: "Type-safe, no-std field access and reflection.",
  ),
  (
    id: "rectree",
    repo: "voxell-tech/rectree",
    blurb: "User interfaces as a tree of rectangles.",
  ),
  (
    id: "sparse_map",
    repo: "nixonyh/sparse_map",
    blurb: "A sparse map with stable generational keys.",
  ),
  (
    id: "lenz",
    repo: "nixonyh/lenz",
    blurb: "Compile-time paths to nested fields, as reusable handles.",
  ),
)
