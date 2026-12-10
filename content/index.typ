#import "@tola/source:0.0.0": tola-meta
#import "/components/visuals.typ" as vis
#import "/data/projects.typ": foundations, projects
#import "/shared/links.typ": links
#import "/components/contributors.typ": contributor-strip

#tola-meta((
  title: none,
  summary: "Voxell builds open-source Rust tools for makers: MotionGfx for motion graphics, Fynix for UI, Velyst for interactive Typst, and Hamlet for leading AI agents.",
))

#let by-id = projects.map(p => (p.id, p)).to-dict()

// Hero: assets/js/voxels.js draws the voxel field into the canvas;
// the kit's demo-bootstrap.js loads it through `data-demo-src`.
#html.elem("section", attrs: (
  class: "hero",
  data-demo-src: "/js/voxels.js",
))[
  #html.div(class: "hero-copy")[
    #html.p(class: "hero-eyebrow")[
      #html.span(class: "hero-dot")[]
      Open source, written in Rust
    ]
    #html.h1(class: "hero-title")[
      Building tools to solve #html.span(class: "hero-em")[real],
      #html.span(class: "hero-em")[challenging] problems.
    ]
    #html.div(class: "hero-actions", {
      html.a(class: "button button-primary", href: "#projects")[
        See What We Build ↓
      ]
      html.a(
        class: "button",
        href: links.discord,
        ..vis.external,
        {
          vis.icon("discord")
          [Join the Discord]
        },
      )
    })
    #html.p(class: "hero-stats")[
      #html.span[
        #html.elem("strong", attrs: (data-stars-total: ""))[817]
        stars on GitHub
      ]
      #html.span(class: "hero-stats-sep", aria-hidden: true)[/]
      #html.span[
        #html.elem("strong", attrs: (data-repo-count: ""))[20]
        open-source repos
      ]
    ]
  ]
  // The voxel sculpture, beside the words.
  #html.div(class: "hero-art")[
    #html.elem("canvas", attrs: (
      class: "voxel-field",
      aria-hidden: "true",
    ))[]
  ]
]

// Projects: the four on show, two by two, each with its clip.
#html.elem("section", attrs: (
  id: "projects",
  class: "section scroll-mt-16",
))[
  #vis.heading(
    [Projects],
    [What We're Building],
    body: [Every one of these is free and open source.],
    action: html.a(class: "text-link", href: "/projects/")[All Projects →],
  )
  // Built in code, not markup: whitespace between markup lines
  // becomes elements, and each would take a cell of the grid.
  #html.div(class: "grid gap-5 md:grid-cols-2", {
    for id in ("motiongfx", "fynix", "velyst", "hamlet") {
      vis.card(by-id.at(id), featured: true)
    }
  })
]

// The small crates underneath.
#html.section(class: "section section-tight")[
  #vis.heading(
    [Foundations],
    [The Small Crates Underneath],
    body: [Pieces the projects above are built from, each usable on its
      own.],
  )
  #html.div(class: "grid gap-px sm:grid-cols-2 lg:grid-cols-4 crates", {
    for c in foundations { vis.crate-card(c) }
  })
]

// Community.
#html.section(class: "section section-tight")[
  #html.div(class: "community")[
    #html.div[
      #html.p(class: "section-label")[Community]
      #html.h2(class: "section-title")[Build It With Us]
      #html.p(class: "section-lede")[
        Pick an issue from the roadmaps, or come say hi on Discord.
        Donations on Open Collective keep the work going.
      ]
    ]
    #html.div(class: "flex flex-col", {
      vis.way-in(
        links.discord,
        "discord",
        [Discord],
        [Chat with the people who build it.],
      )
      vis.way-in(
        "/roadmaps/",
        "github",
        [Roadmaps],
        [Open issues you can pick up.],
        leaves: false,
      )
      vis.way-in(
        links.opencollective,
        "opencollective",
        [Open Collective],
        [Fund the work.],
      )
      vis.way-in(
        links.blog,
        "/images/icons/blog.svg",
        [Blog],
        [How the projects work.],
      )
    })
    #contributor-strip
  ]
]
