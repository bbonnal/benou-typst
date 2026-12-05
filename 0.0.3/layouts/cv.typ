// Curriculum vitae layout — compact, single-column, B&W by default

#import "../utils/colors.typ": accent-palette, set-accent
#import "../utils/document.typ": doc-identity, doc-meta
#import "../utils/theme.typ": ink, rule, styles
#import "../utils/typography.typ": font-sans
#import "../utils/versioning.typ": git-stamp
#import "../components/figures.typ": figure-rules

#let st = styles.cv

// Doc-ID and build stamp, separated by a bar when both are present. Pulled out
// of the `set page` call it feeds: inline, this was one 339-character line.
#let _footer(doc-id, show-git) = {
  if doc-id == none and not show-git { return none }
  let parts = ()
  if doc-id != none { parts.push(text(size: st.stamp, fill: ink.quiet, doc-id)) }
  if show-git { parts.push(git-stamp(size: st.stamp, color: ink.quiet)) }
  align(right, parts.join(text(size: st.stamp, fill: ink.quiet)[ | ]))
}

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
  let doc = doc-identity(
    id, code: code, uid: uid, year: year, revision: revision,
    default-type: "CV", show-git: show-git,
  )
  let the-doc-id = doc.id
  let show-git-stamp = doc.show-git
  let pal = accent-palette(accent)

  set document(..doc-meta(
    title: {
      let t = if name != none { name } else { "CV" }
      if title != none { t + " — " + title } else { t }
    },
    author: name,
    doc-id: the-doc-id,
  ))

  set page(paper: paper, margin: st.margin, footer: _footer(the-doc-id, show-git-stamp))
  set text(font: font-sans, size: st.body, lang: lang)
  set par(justify: false, leading: 0.45em)
  set list(indent: 0.5em, body-indent: 0.3em, spacing: 0.8em)
  set enum(indent: 0.5em, body-indent: 0.3em, spacing: 0.4em)

  show: figure-rules

  show heading.where(level: 1): it => {
    v(0.35em)
    stack(dir: ttb, spacing: 4pt,
      text(size: st.h1, weight: "bold", fill: pal.base, smallcaps(it.body)),
      line(length: 100%, stroke: rule.bold + pal.base),
    )
    v(0.2em)
  }

  show heading.where(level: 2): it => {
    v(0.2em)
    text(size: st.h2, weight: "bold", fill: pal.dark, it.body)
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
      columns: if show-photo { (1fr, st.photo) } else { (1fr,) },
      column-gutter: 12pt,
      align: if show-photo { (left + top, right + top) } else { (left + top,) },
      {
        if name != none { text(size: st.name, weight: "bold", name) }
        if title != none {
          linebreak()
          text(size: st.title, fill: ink.deep, title)
        }
        if contact-items.len() > 0 {
          v(0.3em)
          set text(size: st.small, fill: ink.body)
          grid(columns: (1fr, 1fr), row-gutter: 0.15em, ..contact-items)
        }
      },
      ..if show-photo {
        (box(clip: true, radius: 50%, width: st.photo, height: st.photo, image(photo, width: st.photo)),)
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
        text(fill: ink.body, organization)
      }
      if location != none {
        [ | ]
        text(size: st.small, fill: ink.muted, location)
      }
    },
    text(size: st.small, fill: ink.soft, date-range),
  )

  if description != none {
    set text(size: st.small)
    description
  }
}

#let cv-sub-entry(title, date: none, description: none) = {
  grid(
    columns: (1fr, auto),
    align: (left, right),
    text(style: "italic", size: st.sub, title),
    if date != none { text(style: "italic", size: st.small, fill: ink.soft, date) },
  )
  if description != none {
    set text(size: st.small)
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
    box(fill: pal.tint, inset: (x: 6pt, y: 3pt), radius: 3pt, text(size: st.small, fill: pal.dark, tag))
    h(3pt)
  }
}

#let cv-language(name, level, detail: none) = {
  grid(
    columns: (auto, 1fr),
    column-gutter: 0.8em,
    text(weight: "bold", name),
    {
      text(fill: ink.body, level)
      if detail != none { [ -- ]; text(size: st.small, fill: ink.muted, detail) }
    },
  )
}
