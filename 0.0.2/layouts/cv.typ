#import "../utils/colors.typ": accent-palette, set-accent
#import "../utils/typography.typ": font-sans
#import "../utils/versioning.typ": git-stamp, has-git, resolve-date, provenance-keywords
#import "../utils/docid.typ": format-doc-id, resolve-identity

#let cv(
  name: none,
  title: none,
  photo: none,
  email: none,
  phone: none,
  address: none,
  website: none,
  linkedin: none,
  github: none,
  extra-info: none,
  accent: black,
  lang: "en",
  paper: "a4",
  show-git: auto,
  // Document ID — frozen at creation in .benou-id (`id: toml(".benou-id")`);
  // the loose fields below are the older spelling of the same thing.
  id: none,
  code: none,
  uid: none,
  year: none,
  revision: none,
  body,
) = {
  let show-git-stamp = if show-git == auto { has-git } else { show-git }
  let ident = resolve-identity(id, code: code, uid: uid, year: year, default-type: "CV")
  let the-doc-id = format-doc-id(
    code: ident.code, uid: ident.uid, year: ident.year, date: resolve-date(auto),
    doc-type: ident.doc-type, abbrev: ident.abbrev, revision: revision,
  )
  let pal = accent-palette(accent)

  set document(
    title: {
      let t = if name != none { name } else { "CV" }
      if title != none { t + " — " + title } else { t }
    },
    author: if type(name) == str { (name,) } else { () },
    keywords: provenance-keywords(doc-id: the-doc-id),
  )

  set page(paper: paper, margin: 1cm, footer: if the-doc-id != none or show-git-stamp { align(right, { if the-doc-id != none { text(size: 6pt, fill: luma(160), the-doc-id) }; if the-doc-id != none and show-git-stamp { text(size: 6pt, fill: luma(160))[ | ] }; if show-git-stamp { git-stamp(size: 6pt, color: luma(160)) } }) } else { none })
  set text(font: font-sans, size: 9pt, lang: lang)
  set par(justify: false, leading: 0.45em)
  set list(indent: 0.5em, body-indent: 0.3em, spacing: 0.8em)
  set enum(indent: 0.5em, body-indent: 0.3em, spacing: 0.4em)

  // Captioned tables taller than the text area break instead of overflowing;
  // see the note in report.typ for why this lives in the layout.
  show figure.where(kind: table): set block(breakable: true)

  show heading.where(level: 1): it => {
    v(0.35em)
    stack(dir: ttb, spacing: 4pt,
      text(size: 11pt, weight: "bold", fill: pal.base, smallcaps(it.body)),
      line(length: 100%, stroke: 1pt + pal.base),
    )
    v(0.2em)
  }

  show heading.where(level: 2): it => {
    v(0.2em)
    text(size: 9pt, weight: "bold", fill: pal.dark, it.body)
    v(0.1em)
  }

  // Header
  {
    let show-photo = photo != none

    let contact-items = ()
    if email != none { contact-items.push(email) }
    if phone != none { contact-items.push(phone) }
    if address != none { contact-items.push(address) }
    if website != none { contact-items.push(website) }
    if linkedin != none { contact-items.push[LinkedIn: #linkedin] }
    if github != none { contact-items.push[GitHub: #github] }
    if extra-info != none { contact-items.push(extra-info) }

    grid(
      columns: if show-photo { (1fr, 2.5cm) } else { (1fr,) },
      column-gutter: 12pt,
      align: if show-photo { (left + top, right + top) } else { (left + top,) },
      {
        if name != none { text(size: 20pt, weight: "bold", name) }
        if title != none {
          linebreak()
          text(size: 10pt, fill: luma(60), title)
        }
        if contact-items.len() > 0 {
          v(0.3em)
          set text(size: 8pt, fill: luma(80))
          grid(columns: (1fr, 1fr), row-gutter: 0.15em, ..contact-items)
        }
      },
      ..if show-photo {
        (box(clip: true, radius: 50%, width: 2.5cm, height: 2.5cm, image(photo, width: 2.5cm)),)
      } else { () },
    )
  }

  set-accent(accent)
  body
}

#let cv-entry(
  title: none,
  organization: none,
  location: none,
  start-date: none,
  end-date: none,
  description: none,
) = {
  let date-range = if start-date != none {
    if end-date != none { [#start-date -- #end-date] } else { [#start-date] }
  }

  grid(
    columns: (1fr, auto),
    align: (left, right),
    {
      if title != none { text(weight: "bold", title) }
      if organization != none {
        if title != none { [ | ] }
        text(fill: luma(80), organization)
      }
      if location != none {
        [ | ]
        text(size: 8pt, fill: luma(120), location)
      }
    },
    text(size: 8pt, fill: luma(100), date-range),
  )

  if description != none {
    set text(size: 8pt)
    description
  }
}

#let cv-sub-entry(title, date: none, description: none) = {
  grid(
    columns: (1fr, auto),
    align: (left, right),
    text(style: "italic", size: 8.5pt, title),
    if date != none { text(style: "italic", size: 8pt, fill: luma(100), date) },
  )
  if description != none {
    set text(size: 8pt)
    description
  }
}

#let cv-skill-group(category, ..items) = {
  if items.pos().len() > 0 {
    grid(
      columns: (auto, 1fr),
      column-gutter: 0.6em,
      text(weight: "bold")[#category:],
      items.pos().join[, ],
    )
  } else {
    text(weight: "bold")[#category:]
  }
}

#let cv-skills(accent: black, ..tags) = {
  let pal = accent-palette(accent)
  for tag in tags.pos() {
    box(fill: pal.tint, inset: (x: 6pt, y: 3pt), radius: 3pt, text(size: 8pt, fill: pal.dark, tag))
    h(3pt)
  }
}

#let cv-language(name, level, detail: none) = {
  grid(
    columns: (auto, 1fr),
    column-gutter: 0.8em,
    text(weight: "bold", name),
    {
      text(fill: luma(80), level)
      if detail != none { [ -- ]; text(size: 8pt, fill: luma(120), detail) }
    },
  )
}
