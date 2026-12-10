#import "@tola/source:0.0.0": tola-meta
#import "/components/visuals.typ" as vis
#import "/data/projects.typ": projects

#tola-meta((
  title: "Projects",
  summary: "Every Voxell project: MotionGfx, Fynix, Velyst, Hamlet, Moxie, Xad, and Cornix.",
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
