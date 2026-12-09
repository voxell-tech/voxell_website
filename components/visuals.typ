// Building blocks for voxell.dev's pages.
// Import: #import "/components/visuals.typ" as vis

#import "/shared/site/utils.typ": cls
#import "/shared/links.typ": links

// Opens in a new tab, for links that leave the site.
#let external = (target: "_blank", rel: ("noopener", "noreferrer"))

/// Where a project lives: its site when it has one, else its repo.
#let home(project) = if project.site != none { project.site } else {
  "https://github.com/" + project.repo
}

/// A star count that assets/js/stars.js keeps live. `stars` is the
/// snapshot shown until then. The star is an SVG: Geist Mono has no ★,
/// and the fallback font's is tiny at any size.
#let stars(repo, stars) = html.span(class: "stars")[
  #html.elem("svg", attrs: (
    class: "stars-icon",
    viewBox: "0 0 24 24",
    aria-hidden: "true",
    fill: "currentColor",
  ), html.elem("path", attrs: (
    d: "M12 2.2l2.95 6.3 6.85.75-5.1 4.7 1.4 6.8L12 17.3l-6.1 3.45 1.4-6.8-5.1-4.7 6.85-.75z",
  )))
  #html.elem("span", attrs: (data-stars: repo))[#str(stars)]
]

/// A project's picture: its screenshot, with its clip over it when it
/// has one, or a field of faint voxels when it has neither. A clip
/// loads nothing until assets/js/videos.js plays it on screen, and it
/// stays hidden until it is playing, so the still shows until then,
/// and for good to anyone who asked for less motion or data.
#let media(project) = html.div(class: "card-media")[
  #if project.image != none {
    html.elem("img", attrs: (
      src: "/images/projects/" + project.image,
      alt: project.title + " screenshot",
      loading: "lazy",
      style: "object-position: " + project.at("focus", default: "top"),
    ))
  } else {
    html.div(class: "voxel-pattern")[]
  }
  #if project.at("video", default: none) != none {
    html.elem("video", attrs: (
      src: "/videos/" + project.video + ".mp4",
      muted: "",
      loop: "",
      playsinline: "",
      preload: "none",
      disablepictureinpicture: "",
      data-clip: "",
      aria-hidden: "true",
    ))[]
  }
]

/// The project's own mark, beside its name, or nothing when it has
/// none. A mark drawn for dark backgrounds can have a `logo-light`
/// twin, and each shows only in its theme.
#let logo(project) = {
  let mark(file, class) = html.elem("img", attrs: (
    class: class,
    src: "/images/logos/" + file,
    alt: "",
  ))
  let light = project.at("logo-light", default: none)
  if project.at("logo", default: none) != none {
    mark(project.logo, if light != none { "logo-mark logo-dark" } else {
      "logo-mark"
    })
  }
  if light != none { mark(light, "logo-mark logo-light") }
}

/// Its tags, as one quiet line: "Rust · Bevy · Typst".
#let tags(project) = html.span(class: "card-tags")[
  #project.tags.join(" · ")
]

/// One project as a card: picture on top, words under it. `featured`
/// cards are larger and say a little more.
#let card(project, featured: false) = html.a(
  class: cls("card group", if featured { "card-featured" }),
  href: home(project),
  ..external,
)[
  #media(project)
  #html.div(class: "card-body")[
    #html.div(class: "card-head")[
      #html.h3(class: "card-title")[
        #logo(project)
        #project.title
        #html.span(class: "card-arrow", aria-hidden: true)[↗]
      ]
      #stars(project.repo, project.stars)
    ]
    #html.p(class: "card-blurb")[#project.blurb]
    #tags(project)
  ]
]

/// One project as a row of the projects index: picture beside its
/// name, words and links.
#let row(project) = html.article(class: "project-row")[
  // The title links too, so the picture stays out of the tab order.
  #html.elem("a", attrs: (
    class: "project-row-media",
    href: home(project),
    tabindex: "-1",
    aria-hidden: "true",
    target: "_blank",
    rel: "noopener noreferrer",
  ))[#media(project)]
  #html.div(class: "project-row-body")[
    #tags(project)
    #html.h2(class: "project-row-title")[
      #html.a(href: home(project), ..external)[
        #logo(project)
        #project.title
      ]
    ]
    #html.p(class: "project-row-blurb")[#project.blurb]
    #html.div(class: "project-row-links", {
      if project.site != none {
        html.a(class: "link-pill", href: project.site, ..external)[Website ↗]
      }
      html.a(
        class: "link-pill",
        href: "https://github.com/" + project.repo,
        ..external,
      )[GitHub ↗]
      if project.roadmap {
        html.a(class: "link-pill", href: "/roadmaps/#" + project.id)[
          Roadmap
        ]
      }
      stars(project.repo, project.stars)
    })
  ]
]

/// A small crate: its name, one line, and where it lives.
#let crate-card(c) = html.a(
  class: "crate group",
  href: "https://github.com/" + c.repo,
  ..external,
)[
  #html.span(class: "crate-name")[
    #c.id
    #html.span(class: "card-arrow", aria-hidden: true)[↗]
  ]
  #html.span(class: "crate-blurb")[#c.blurb]
]

/// A section's heading: a small label above its tagline, an optional
/// line under them, and an optional link off to the side. `level`
/// is 1 for a page's own heading.
#let heading(label, title, body: none, action: none, level: 2) = html.div(
  class: if level == 1 { "page-head" } else { "section-head" },
)[
  #html.div[
    #html.p(class: "section-label")[#label]
    #if level == 1 {
      html.h1(class: "page-title")[#title]
    } else {
      html.h2(class: "section-title")[#title]
    }
    #if body != none { html.p(class: "section-lede")[#body] }
  ]
  #if action != none { action }
]

/// A logo drawn in the text colour, from an SVG used as a mask. `src`
/// is a name in shared/icons, or a full path.
#let icon(src) = {
  let url = if src.starts-with("/") { src } else {
    "/icons/" + src + ".svg"
  }
  html.elem("span", attrs: (
    class: "logo",
    style: "--icon: url('" + url + "')",
    aria-hidden: "true",
  ))[]
}

/// One way to take part: a logo, what it is, and a line on why.
#let way-in(href, logo, title, body, leaves: true) = html.a(
  class: "way-in group",
  href: href,
  ..if leaves { external },
  // In code, so no whitespace lands between the flex items.
  {
    html.span(class: "way-in-icon", icon(logo))
    html.span(class: "flex flex-col gap-0.5 min-w-0", {
      html.span(class: "way-in-title", title)
      html.span(class: "way-in-body", body)
    })
    html.span(class: "way-in-arrow", aria-hidden: true)[→]
  },
)
