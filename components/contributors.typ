// The Community section's strip of contributors: a round avatar for everyone who
// has contributed to a voxell-tech repository, each linking to their
// GitHub profile. The list is data/contributors.typ, written by
// scripts/contributors.py. Avatars load from GitHub, lazily.

#import "/data/contributors.typ": contributors
#import "/shared/links.typ": links

#let contributor-strip = html.div(class: "contributors", {
  html.p(class: "contributors-label", {
    html.strong[Voxell is all of us.]
    [ ]
    html.elem(
      "span",
      attrs: (data-contributor-count: ""),
      str(contributors.len()),
    )
    [ people have built it, on ]
    html.a(
      href: links.github,
      target: "_blank",
      rel: ("noopener", "noreferrer"),
    )[GitHub]
    [.]
  })
  html.ul(
    class: "contributors-list",
    for c in contributors {
      html.li(html.a(
        href: "https://github.com/" + c.login,
        target: "_blank",
        rel: ("noopener", "noreferrer"),
        title: c.login,
        aria-label: c.login + " on GitHub",
        html.elem("img", attrs: (
          src: "https://avatars.githubusercontent.com/u/" + str(c.id) + "?v=4&s=64",
          alt: "",
          width: "28",
          height: "28",
          loading: "lazy",
        )),
      ))
    },
  )
})
