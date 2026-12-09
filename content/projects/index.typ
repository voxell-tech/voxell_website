#import "@tola/source:0.0.0": tola-meta
#import "/components/visuals.typ" as vis
#import "/data/projects.typ": foundations, projects

#tola-meta((
  title: "Projects",
  summary: "Every Voxell project: MotionGfx, Fynix, Velyst, Hamlet, Moxie, Xad, Cornix, and the small crates they're built on.",
))

#html.section(class: "section page-top")[
  #vis.heading(
    [Projects],
    [Everything We Make],
    body: [All free and open source, mostly Rust, often Bevy.],
    level: 1,
  )
  #html.div(class: "flex flex-col", {
    for p in projects { vis.row(p) }
  })
]

#html.section(class: "section section-tight")[
  #vis.heading(
    [Foundations],
    [The Small Crates Underneath],
    body: [Building blocks the projects above use, each usable on its
      own.],
  )
  #html.div(class: "grid gap-px sm:grid-cols-2 lg:grid-cols-4 crates", {
    for c in foundations { vis.crate-card(c) }
  })
]
