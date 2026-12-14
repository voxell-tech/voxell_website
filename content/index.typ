#import "@tola/source:0.0.0": tola-meta
#import "/components/visuals.typ" as vis
#import "/data/projects.typ": projects
#import "/shared/links.typ": links
#import "/components/contributors.typ": contributor-strip

#tola-meta((
  title: none,
  summary: "Voxell makes Hamlet, for leading AI agents, and Orygami, a canvas you talk to, on its own open-source Rust tools: MotionGfx for motion graphics, Fynix for UI, and Velyst for interactive Typst.",
))

#let by-id = projects.map(p => (p.id, p)).to-dict()

// Hero: assets/js/voxels.js draws the voxel field into the canvas;
// the kit's demo-bootstrap.js loads it through `data-demo-src`.
#html.elem("section", attrs: (
  class: "hero",
  data-demo-src: "/js/voxels.js",
))[
  #html.div(class: "hero-copy")[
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
        #html.elem("strong", attrs: (data-stars-total: ""))[841]
        stars on GitHub
      ]
      #html.span(class: "hero-stats-sep", aria-hidden: true)[/]
      #html.span[
        #html.elem("strong", attrs: (data-repo-count: ""))[21]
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

// Projects: the apps first, two by two, then the libraries they are
// built on, three across, each with its clip. The grids are built in code, not
// markup: whitespace between markup lines becomes elements, and each
// would take a cell of the grid.
#html.elem("section", attrs: (
  id: "projects",
  class: "section scroll-mt-16",
))[
  #vis.heading(
    [Apps],
    [What We Make],
    body: [Built on our own libraries, below.],
  )
  #html.div(class: "grid gap-5 md:grid-cols-2", {
    for id in ("hamlet", "orygami") {
      vis.card(by-id.at(id), featured: true)
    }
  })
]

#html.elem("section", attrs: (
  id: "libraries",
  class: "section scroll-mt-16",
))[
  #vis.heading(
    [Libraries],
    [What We're Building],
    body: [Every one of these is free and open source.],
  )
  #html.div(class: "grid gap-5 md:grid-cols-2 lg:grid-cols-3", {
    for id in ("motiongfx", "fynix", "velyst") {
      vis.card(by-id.at(id), featured: true)
    }
  })
]

// Community.
#html.section(class: "section section-tight")[
  #html.div(class: "community")[
    #html.div[
      #html.p(class: "section-label")[Community]
      #html.h2(class: "section-title")[Build It With Us]
      #html.p(class: "section-lede")[
        Pick up an open issue on GitHub, or come say hi on Discord.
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
        links.github,
        "github",
        [GitHub],
        [Open issues you can pick up.],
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
