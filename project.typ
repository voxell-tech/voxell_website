// What the shared site kit (shared/site/) needs to know about
// voxell.dev. The site's title, description, and origin live in
// tola.toml's [site].

#import "/shared/links.typ": links

#let project = (
  // No `repo`: the home page describes Voxell as an organization.
  same-as: (
    links.github,
    links.youtube,
    links.linkedin,
    links.reddit,
    links.instagram,
  ),
  // Social preview card, 1200x630 (assets/images/og.png, made from
  // scripts/og-image.typ). Bump `v` whenever the image changes:
  // Discord, X, and others cache preview images by URL.
  og-image: "/images/og.png?v=3",
  og-image-alt: "Voxell: building tools to solve real, challenging problems. A voxel cube in cyan and purple.",
  // An embed's side on Discord, and a phone's browser bar.
  theme-color: "#78dce8",
  // The Voxell logo and its name.
  brand: html.span(class: "brand", {
    html.elem("img", attrs: (src: "/icons/voxell.svg", alt: ""))
    html.span[Voxell]
  }),
  nav: parts => (
    (label: [Projects], href: "/projects/", match: "/projects"),
    (label: [Roadmaps], href: "/roadmaps/", match: "/roadmaps"),
    (label: [Blog], href: links.blog, external: true),
    (separator: true),
    (
      label: (parts.nav-icon)("github.svg", "GitHub"),
      href: links.github,
      external: true,
    ),
    (
      label: (parts.nav-icon)("discord.svg", "Discord"),
      href: links.discord,
      external: true,
    ),
    (
      label: parts.donate-button,
      href: links.opencollective,
      external: true,
      pinned: true,
    ),
  ),
  // Sections pad themselves, so the hero can span the window.
  main-class: "",
  // The nav and footer line up with the sections' column.
  chrome-width: "max-w-6xl",
  // Words, not badges, so the nav can breathe.
  nav-gap: "gap-5",
  chapters: (),
  scripts: ("/js/stars.js", "/js/contributors.js", "/js/videos.js"),
)
