// Theorem environments: theorem, definition, lemma, proof, etc.

#import "../utils/colors.typ": accent-palette, get-accent

#let _thm-counter = counter("benou-thm")
#let _thm-section = counter("benou-thm-section")

#let thm-rules(body, level: 1) = {
  show heading.where(level: level): it => {
    _thm-section.step()
    _thm-counter.update(0)
    it
  }
  body
}

#let _thm-box(
  body,
  kind: "theorem",
  supplement: auto,
  title: none,
  numbered: true,
  accent: auto,
  width: 100%,
  inset: 12pt,
  radius: 3pt,
) = context {
  let accent = if accent == auto { get-accent() } else { accent }
  let pal = accent-palette(accent)

  let name = if supplement == auto {
    let first = upper(kind.first())
    first + kind.slice(1)
  } else { supplement }

  if numbered { _thm-counter.step() }

  block(
    width: width,
    stroke: (left: 3pt + pal.base),
    fill: pal.tint,
    radius: radius,
    inset: inset,
    {
      text(weight: "bold", fill: pal.dark, {
        name
        if numbered {
          context {
            let s = _thm-section.get().first()
            let t = _thm-counter.get().first()
            [ #s.#t]
          }
        }
        if title != none [ (#title)]
      })
      [. ]
      body
    },
  )
}

#let theorem(body, title: none, accent: auto) = _thm-box(body, kind: "theorem", title: title, accent: accent)
#let definition(body, title: none, accent: auto) = _thm-box(body, kind: "definition", title: title, accent: accent)
#let lemma(body, title: none, accent: auto) = _thm-box(body, kind: "lemma", title: title, accent: accent)
#let proposition(body, title: none, accent: auto) = _thm-box(body, kind: "proposition", title: title, accent: accent)
#let corollary(body, title: none, accent: auto) = _thm-box(body, kind: "corollary", title: title, accent: accent)
#let example(body, title: none, accent: auto) = _thm-box(body, kind: "example", title: title, accent: accent)
#let remark(body, title: none, accent: auto) = _thm-box(body, kind: "remark", title: title, numbered: false, accent: accent)

#let proof(
  body,
  title: none,
  qed: sym.square.filled,
  accent: auto,
  width: 100%,
  inset: 12pt,
  radius: 3pt,
) = context {
  let accent = if accent == auto { get-accent() } else { accent }
  let pal = accent-palette(accent)

  block(
    width: width,
    stroke: (left: 2pt + pal.border),
    radius: radius,
    inset: inset,
    {
      text(weight: "bold", fill: pal.dark, {
        [Proof]
        if title != none [ (#title)]
      })
      [. ]
      body
      if qed != none {
        h(1fr)
        qed
      }
    },
  )
}
