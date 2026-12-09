// Social preview card (Open Graph / Twitter), 1200x630 at 1pt = 1px:
// what Discord, X and others show for a link to voxell.dev.
// Regenerate after editing:
//   typst compile --root . --ppi 72 scripts/og-image.typ assets/images/og.png
// then bump `og-image`'s `v` in project.typ, so caches fetch it again.
//
// It follows the home page's hero: the eyebrow, the headline with its
// two words in the accent, and a voxel cube in the hero's colours, cyan
// below rising to purple above (assets/js/voxels.js).

#set page(width: 1200pt, height: 630pt, margin: 0pt, fill: rgb("#19181a"))
#set text(font: "Helvetica Neue", fill: rgb("#fcfcfa"))

#let bg = rgb("#19181a")
#let accent = rgb("#78dce8")
#let muted = rgb("#939293")
#let low = rgb("#78dce8")
#let high = rgb("#ab9df2")

// A cube of voxels seen from above, front corner nearest. Cell (i, j,
// k): i runs down to the right, j down to the left, k up. Each cube is
// drawn a little smaller than its cell, so the grid reads as voxels.
#let n = 3
#let s = 72.0
#let fill-k = 0.88
#let hw = s * 0.866
#let hh = s * 0.5
#let at(i, j, k) = ((i - j) * hw, (i + j) * hh - k * s)
#let voxel(i, j, k) = {
  let c = color.mix((low, 100% - k / (n - 1) * 100%), (high, k / (n - 1) * 100%), space: oklab)
  let g = (1 - fill-k) / 2
  let (x0, y0) = at(i + g, j + g, k + g)
  let w = fill-k
  let p(a, b, h) = {
    let (x, y) = at(i + g + a * w, j + g + b * w, k + g + h * w)
    (x * 1pt, y * 1pt)
  }
  let face(pts, shade) = place(top + left, polygon(
    fill: color.mix((c, 100% - shade), (bg, shade)),
    ..pts,
  ))
  // The two sides that face us, then the top.
  face((p(1, 0, 0), p(1, 1, 0), p(1, 1, 1), p(1, 0, 1)), 38%)
  face((p(0, 1, 0), p(1, 1, 0), p(1, 1, 1), p(0, 1, 1)), 52%)
  face((p(0, 0, 1), p(1, 0, 1), p(1, 1, 1), p(0, 1, 1)), 0%)
}
// Every cell but the nearest top corner, which shows it is made of
// voxels. Far to near, low to high, so nearer cubes cover farther ones.
#let cells = {
  let all = range(n).map(i => range(n).map(j => range(n).map(k => (i, j, k)))).flatten().chunks(3)
  let kept = all.filter(((i, j, k)) => not (i == n - 1 and j == n - 1 and k == n - 1))
  kept.sorted(key: ((i, j, k)) => (i + j) * 10 + k)
}
#place(top + left, dx: 960pt, dy: 318pt, {
  for (i, j, k) in cells { voxel(i, j, k) }
})

// The words, on the left.
#place(top + left, dx: 72pt, dy: 92pt, {
  box(
    stroke: 1.5pt + rgb("#fcfcfa").transparentize(80%),
    radius: 999pt,
    inset: (x: 16pt, y: 9pt),
  )[
    #box(circle(radius: 5pt, fill: rgb("#a9dc76")), baseline: -2pt)
    #h(8pt)
    #text(font: "Menlo", size: 18pt, fill: rgb("#c1c0c0"))[Open source, written in Rust]
  ]
  v(30pt)
  set par(leading: 14pt)
  text(size: 64pt, weight: "bold", tracking: -1.8pt)[
    Building tools \
    to solve #text(fill: accent)[real], \
    #text(fill: accent)[challenging] problems.
  ]
})

#place(bottom + left, dx: 72pt, dy: -62pt, {
  box(image("../shared/icons/voxell.svg", height: 34pt), baseline: 9pt)
  h(14pt)
  text(size: 28pt, weight: "bold")[Voxell]
  h(18pt)
  text(size: 24pt, fill: muted)[voxell.dev]
})
