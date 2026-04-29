// Curriculum Vitae layout — compact, print-optimized

#import "../utils/colors.typ": accent-palette, set-accent
#import "../utils/typography.typ": font-sans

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
  accent: black,
  lang: "en",
  body,
) = {
  let pal = accent-palette(accent)

  set page(
    paper: "a4",
    margin: 1cm,
    header: context {
      let page-num = counter(page).get().first()
      if page-num > 1 {
        grid(
          columns: (1fr, auto),
          align: (left, right),
          text(size: 8pt, fill: luma(120), if name != none { name } else { "" }),
          text(size: 8pt, fill: luma(120), str(page-num)),
        )
        line(length: 100%, stroke: 0.3pt + luma(220))
      }
    },
    footer: none,
  )

  set text(font: font-sans, size: 9pt, lang: lang)
  set par(justify: false, leading: 0.52em)

  show heading.where(level: 1): it => {
    v(0.5em)
    text(size: 11pt, weight: "bold", fill: pal.base, smallcaps(it.body))
    v(0.15em)
    line(length: 100%, stroke: 1pt + pal.base)
    v(0.3em)
  }

  show heading.where(level: 2): it => {
    v(0.3em)
    text(size: 9pt, weight: "bold", fill: pal.dark, it.body)
    v(0.15em)
  }

  let show-photo = photo != none
  let photo-content = if photo != none {
    box(clip: true, radius: 50%, width: 2.5cm, height: 2.5cm, image(photo, width: 2.5cm))
  }

  // Header: name + details left, photo right (optional)
  {
    set par(first-line-indent: 0pt)

    let contact-items = ()
    if email != none { contact-items.push(email) }
    if phone != none { contact-items.push(phone) }
    if address != none { contact-items.push(address) }
    if website != none { contact-items.push(website) }
    if linkedin != none { contact-items.push[LinkedIn: #linkedin] }
    if github != none { contact-items.push[GitHub: #github] }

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
          v(0.4em)
          set text(size: 8pt, fill: luma(80))
          grid(
            columns: (1fr, 1fr),
            row-gutter: 0.15em,
            ..contact-items,
          )
        }
      },
      ..if show-photo { (photo-content,) } else { () },
    )
    v(0.3em)
    line(length: 100%, stroke: 1pt + pal.base)
  }

  set-accent(accent)
  body
}

// Timeline entry for experience/education sections
#let cv-entry(
  title: none,
  organization: none,
  location: none,
  start-date: none,
  end-date: none,
  description: none,
) = {
  let date-range = {
    if start-date != none {
      str(start-date)
      if end-date != none { [ -- #end-date] }
    }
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
    v(0.15em)
    set text(size: 8pt)
    description
  }

  v(0.35em)
}

// Categorized skill line: "Category: item1, item2, item3"
#let cv-skill-group(category, ..items) = {
  grid(
    columns: (auto, 1fr),
    column-gutter: 0.6em,
    text(weight: "bold")[#category:],
    items.pos().join[, ],
  )
  v(0.15em)
}

// Skill tags (kept for backward compat)
#let cv-skills(accent: black, ..tags) = {
  let pal = accent-palette(accent)
  for tag in tags.pos() {
    box(
      fill: pal.tint,
      inset: (x: 6pt, y: 3pt),
      radius: 3pt,
      text(size: 8pt, fill: pal.dark, tag),
    )
    h(3pt)
  }
}

// Language entry
#let cv-language(name, level, detail: none) = {
  grid(
    columns: (auto, 1fr),
    column-gutter: 0.8em,
    text(weight: "bold", name),
    {
      text(fill: luma(80), level)
      if detail != none {
        [ -- ]
        text(size: 8pt, fill: luma(120), detail)
      }
    },
  )
  v(0.2em)
}
