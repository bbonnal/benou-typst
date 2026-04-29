// Algorithm / pseudocode blocks with line numbering

#import "../utils/colors.typ": accent-palette, get-accent

#let _algo-counter = counter("benou-algo")

#let _kw(word) = text(weight: "bold")[#smallcaps[#word]]

#let algo-comment(body) = {
  h(1fr)
  text(fill: luma(120), style: "italic", sym.triangle.stroked.r + [ ] + body)
}

#let algo-line(body) = (body,)

#let algo-return(expr) = ([#_kw[return] #expr],)

#let algo-if(cond, body, else-body: none) = {
  let lines = ([#_kw[if] #cond #_kw[then]],)
  for item in body { lines.push(pad(left: 1.5em, item)) }
  if else-body != none {
    lines.push(_kw[else])
    for item in else-body { lines.push(pad(left: 1.5em, item)) }
  }
  lines.push(_kw[end if])
  lines
}

#let algo-for(iter, body) = {
  let lines = ([#_kw[for] #iter #_kw[do]],)
  for item in body { lines.push(pad(left: 1.5em, item)) }
  lines.push(_kw[end for])
  lines
}

#let algo-while(cond, body) = {
  let lines = ([#_kw[while] #cond #_kw[do]],)
  for item in body { lines.push(pad(left: 1.5em, item)) }
  lines.push(_kw[end while])
  lines
}

#let algo-func(name, args, body) = {
  let lines = ([#_kw[function] #smallcaps[#name]\(#args\)],)
  for item in body { lines.push(pad(left: 1.5em, item)) }
  lines.push(_kw[end function])
  lines
}

#let algorithm(
  ..args,
  caption: none,
  supplement: "Algorithm",
  accent: auto,
  line-numbers: true,
  font-size: 10pt,
  inset: 10pt,
  radius: 3pt,
  width: 100%,
) = context {
  let accent = if accent == auto { get-accent() } else { accent }
  let pal = accent-palette(accent)

  _algo-counter.step()

  let header-bar = block(
    width: 100%,
    fill: pal.base,
    inset: (x: inset, y: 6pt),
    radius: (top: radius),
    text(fill: white, weight: "bold", size: font-size, {
      supplement
      context [ #_algo-counter.get().first()]
      if caption != none [: #caption]
    }),
  )

  let items = args.pos().flatten()

  let rendered-body = {
    set text(size: font-size)
    for (i, item) in items.enumerate() {
      let n = i + 1
      let row = if line-numbers {
        grid(
          columns: (2em, 1fr),
          column-gutter: 0.5em,
          align: (right + top, left + top),
          text(fill: luma(160), size: 0.85em, str(n)),
          item,
        )
      } else {
        item
      }
      block(spacing: 0.35em, row)
    }
  }

  let body-block = block(
    width: 100%,
    fill: pal.tint,
    stroke: (left: 1pt + pal.border, right: 1pt + pal.border, bottom: 1pt + pal.border),
    inset: inset,
    radius: (bottom: radius),
    rendered-body,
  )

  let framed = {
    set block(spacing: 0pt)
    header-bar
    body-block
  }

  if caption != none {
    figure(framed, caption: none, kind: "algorithm", supplement: supplement)
  } else {
    framed
  }
}
