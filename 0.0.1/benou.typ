// benou.typ
// A Typst template for Benou documents
// Version 1.0 - 2024

#let default-logo = read("assets/logo.pdf", encoding: none)

#let benou(
  // Document metadata
  doc-type: "Technical Report",
  title: none,
  author: none,
  date: datetime.today(),
  
  // Document ID components
  doc-id: none,
  code: "BENOU",
  subcode: "",
  sequence: none,
  year: none,
  revision: none,
  
  // Flags and options
  draft: false,
  confidential: false,
  not-for-publication: false,
  deprecated: none,
  superseded: none,
  no-disclaimer: false,
  no-title-date: false,
  short: false,
  
  // Logos
  logo: default-logo,
  sub-logo: none,
  
  // Person in charge
  person-in-charge: none,
  
  // Content
  body
) = {
  
  // Document type abbreviations
  let type-abbrev = (
    "General Announcement": "GA",
    "Technical Report": "TR",
    "Engineering Policy": "EP",
    "Documentation": "DOC",
    "Proposal": "PR",
    "Datasheet": "DS",
    "Weekly Report": "WR",
  )
  
  // Generate document ID
  let the-doc-id = if doc-id != none {
    doc-id
  } else if sequence != none {
    let y = if year != none { str(year).slice(2) } else { str(date.year()).slice(2) }
    let seq-str = str(sequence)
    let seq = "0000".slice(0, calc.max(0, 4 - seq-str.len())) + seq-str
    let abbrev = type-abbrev.at(doc-type, default: "DOC")
    let rev-text = if revision != none { " Rev." + str(revision) } else { "" }
    code + subcode + "-" + y + seq + abbrev + rev-text
  } else {
    none
  }
  
  // Page setup
  set page(
    paper: "a4",
    margin: (
      left: 1in,
      right: 1in,
      top: 1in,
      bottom: 1in,
    ),
    header: context {
      let page-num = counter(page).get().first()
      if page-num > 1 and not short {
        grid(
          columns: (1fr, auto),
          align: (left, right),
          {
            let headings = query(selector(heading).before(here()))
            if headings.len() > 0 {
              headings.last().body
            }
          },
          if the-doc-id != none { the-doc-id }
        )
        line(length: 100%, stroke: 0.5pt)
      }
    },
    footer: context {
      let page-num = counter(page).get().first()
      let total-pages = counter(page).final().first()
      if page-num > 1 and not short {
        line(length: 100%, stroke: 0.5pt)
        grid(
          columns: (1fr, auto, 1fr),
          align: (left, center, right),
          {
            if no-disclaimer {
              date.display("[day]/[month]/[year]")
            } else {
              [© #date.year() Benou]
            }
          },
          if not-for-publication {
            text(weight: "bold")[Not For Publication]
          },
          [#page-num / #total-pages]
        )
      }
    }
  )
  
  // Font setup
  set text(
    font: "Source Sans Pro",
    size: 11pt,
  )
  
  set par(justify: true)
  
  // Heading styles
  show heading.where(level: 1): it => {
    pagebreak(weak: true)
    set text(size: 16pt, weight: "bold")
    block(spacing: 1.5em, it)
  }
  
  show heading.where(level: 2): it => {
    set text(size: 14pt, weight: "bold")
    block(above: 1.2em, below: 0.8em, it)
  }
  
  // Watermarks
  if draft or confidential {
    place(
      center + horizon,
      text(
        size: 72pt,
        fill: rgb(0, 0, 0, 10),
        weight: "bold",
        rotate(45deg, if draft { "DRAFT" } else { "CONFIDENTIAL" })
      )
    )
  }
  
  // Title page
  if not short {
    page(
      header: none,
      footer: none,
    )[
      #set align(right)
      #v(2em)
      
      // Top logos
      // Top logos
      #context {
        place(
          top + left,
          dy: 4em,
          if logo != none { image(logo, height: 3em) }
        )
        
        if sub-logo != none {
          place(
            top + left,
            dx: 1em,
            dy: 8em,
            sub-logo
          )
        }
      }
      
      #line(length: 100%)
      #v(1em)
      
      #if the-doc-id != none {
        text(the-doc-id)
        v(1em)
      }
      
      #text(size: 20pt, weight: "bold", doc-type)
      #v(1em)
      
      #line(length: 100%)
      #v(1em)
      
      #if title != none {
        text(size: 20pt, weight: "bold", title)
        v(1em)
        line(length: 100%)
        v(1em)
      }
      
      #if not no-title-date {
        date.display("[day]/[month]/[year]")
        linebreak()
      }
      
      #if author != none {
        text([by #author])
        v(1em)
      }
      
      // Warnings
      #if deprecated != none {
        text(fill: red, weight: "bold")[
          THIS DOCUMENT IS DEPRECATED#if type(deprecated) == str [ SINCE #deprecated]. FOR REFERENCE ONLY.
        ]
        v(0.5em)
      }
      
      #if superseded != none {
        text(fill: red, weight: "bold")[
          THIS DOCUMENT IS SUPERSEDED#if type(superseded) == str [ BY #superseded]. FOR REFERENCE ONLY.
        ]
        v(0.5em)
      }
      
      // Not for publication notice
      #if not-for-publication {
        place(
          center + horizon,
          dy: 30%,
          block(
            width: 80%,
            align(center)[
              #text(size: 14pt, weight: "bold")[
                Important notice:\
                this document is for internal use only and is not intended for distribution to the public.
              ]
            ]
          )
        )
      }
    ]
  } else {
    // Short version - inline title
    set align(right)
    v(2em)
    line(length: 100%)
    v(1em)
    if the-doc-id != none {
      text(the-doc-id)
      v(1em)
    }
    text(size: 20pt, weight: "bold", doc-type)
    v(1em)
    line(length: 100%)
    v(1em)
    if title != none {
      text(size: 20pt, weight: "bold", title)
      v(1em)
      line(length: 100%)
      v(1em)
    }
    if not no-title-date {
      date.display("[day]/[month]/[year]")
      linebreak()
    }
    if author != none {
      text([by #author])
      v(1em)
    }
    v(1.5em)
    set align(left)
  }
  
  // Main content
  body
  
  // Disclaimer page
  if not no-disclaimer and not short {
    pagebreak()
    v(1fr)
    
    block(
      width: 100%,
      align(center)[
        #text(weight: "bold", size: 12pt)[DISCLAIMER]
        
        #v(1em)
        
        #set text(size: 9pt)
        #set par(justify: true)
        
        This document is the property of the author.
        
        The author takes great care when presenting information in its documents but cannot guarantee that published content is accurate, up-to-date, reliable, or complete.
        
        The author reserves the right to modify or erase content in this document without prior notice and at any time.
        
        No license, express or implied, to any intellectual property right is granted by this document.
        
        The information contained in these documents is confidential, privileged and only for the information of the intended recipient and may not be used, published or redistributed without the prior written consent of the author.
        
        The author cannot be held liable for the use of and reliance of the opinions, estimates, forecasts and findings in these documents.
        
        #v(1em)
        
        © #date.year() Benou -- Some rights reserved
      ]
    )
  }
}

