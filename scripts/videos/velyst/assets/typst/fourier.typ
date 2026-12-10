// A square wave's Fourier series: the terms, and the waves they add up
// to. `t` is the time into the loop; what the terms' labelled groups
// (t0 to t4 and p in the equation; c0 to c4 and sum in the plot) show of themselves is traced from Rust.

#let LOOP = 9.2
#let ink = rgb("#fcfcfa")
// monokai_vox: cyan, purple, pink, orange, green.
#let cols = ("#78dce8", "#ab9df2", "#ff6188", "#fc9867", "#a9dc76").map(rgb)

#let smooth(x) = { let x = calc.max(0, calc.min(1, x)); x * x * (3 - 2 * x) }
#let mark(name) = [#box()#label(name)]
#let grp(name, body) = [#box()#label(name + "-start")#body#box()#label(name + "-end")]

// How far term `k` has come in (Rust's `terms` in step with it).
#let amount(k, a) = if k == 0 { 1.0 } else { a.at(k - 1) }

#let eqn(a) = {
  set text(size: 35pt, fill: ink, stroke: 1pt + ink)
  context {
    let term(k) = {
      let m = str(2 * k + 1)
      let col = cols.at(k)
      if k == 0 { return text(fill: col, stroke: 1pt + col, $sin x$) }
      let body = text(fill: col, stroke: 1pt + col, $#h(9pt) + #h(9pt) display(frac(sin #m x, #m))$)
      // Room for the term opens as it's written.
      let open = smooth(amount(k, a) * 3)
      [#grp("t" + str(k), body)#h(-measure(body).width * (1 - open))]
    }
    $ #mark("t0-start")f(x) = 4/pi #h(8pt) lr(( #term(0)#mark("t0-end")#for k in range(1, 5) { if amount(k, a) > 0 { term(k) } }#mark("p-start") ), size: #100pt)#mark("p-end") $
  }
}

#let plot(t, a) = {
  let (w, h, n) = (860pt, 100pt, 500)
  let shift = t / LOOP * 2 * calc.pi
  let xs = range(n + 1).map(i => i / n * 4 * calc.pi - shift)
  let wave(k, x) = calc.sin((2 * k + 1) * x) / (2 * k + 1) * 4 / calc.pi
  let draw(f, st) = {
    let pts = xs.enumerate().map(((i, x)) => (i / n * w, -f(x) * h))
    curve(stroke: st, curve.move(pts.at(0)), ..pts.slice(1).map(p => curve.line(p)))
  }
  box(width: w, height: 0pt, {
    place(line(length: w, stroke: 1pt + rgb("#2d2a2e")))
    for k in range(5) {
      if amount(k, a) == 0 { continue }
      place([#box()#label("c" + str(k) + "-start")])
      place(draw(x => wave(k, x), (paint: cols.at(k).transparentize(45%), thickness: 2.2pt)))
      place([#box()#label("c" + str(k) + "-end")])
    }
    // The sum, each term growing in as it's written.
    place(mark("sum-start"))
    place(draw(
      x => range(5).map(k => smooth(amount(k, a)) * wave(k, x)).sum(),
      (paint: ink, thickness: 5pt, join: "round"),
    ))
    place(mark("sum-end"))
  })
}

#let main(t, a1, a2, a3, a4) = {
  let a = (a1, a2, a3, a4)
  block(width: 960pt, height: 600pt, {
    place(top + center, dy: 70pt, box(height: 110pt, align(horizon, eqn(a))))
    place(top + left, dx: 50pt, dy: 385pt, plot(t, a))
  })
}
