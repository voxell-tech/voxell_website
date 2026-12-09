#import "@tola/source:0.0.0": tola-meta

// GitHub Pages serves /404.html for any URL that doesn't exist, so
// this page is published at exactly that path.
#tola-meta((
  title: "Page Not Found",
  permalink: "/404.html",
  noindex: true,
))

#html.section(class: "section text-center py-32")[
  #html.p(class: "font-mono text-sm text-muted mb-4")[404]
  #html.h1(class: "page-title mb-4")[
    Page Not Found
  ]
  #html.p(class: "text-muted text-lg mb-8")[
    This page doesn't exist, or it moved.
  ]
  #html.div(class: "flex flex-wrap justify-center gap-3", {
    html.a(class: "button button-primary", href: "/")[Go Home]
    html.a(class: "button", href: "/projects/")[See Projects]
  })
]
