// Small monochrome icons, named the way the Nerd Fonts cheat sheet names them.
//
// The glyphs come out of the Nerd Font already vendored in the package repo's
// fonts/ dir (the same file `font-mono` uses), so an icon costs no external
// package, no download and no extra font file — it is a character, drawn in
// the current ink at the current size, and it survives a B&W laser printer
// because there was never any colour in it to lose.
//
// Every one of the ~10 400 icons in that font is reachable by its published
// name, so picking a different one is a matter of browsing
// https://www.nerdfonts.com/cheat-sheet and pasting what it says:
//
//   #icon("nf-cod-warning")       a name straight off the cheat sheet
//   #icon("cod-warning")          the "nf-" is optional
//   #icon("warning")              or a benou alias from the table below
//   #icon("check", fill: gray)    same glyph, quieter
//   #icon("branch", size: 1.4em)  bigger than the surrounding text
//
// To change what a callout shows, edit the right-hand side of its alias —
// there are no codepoints anywhere in this file to look up or keep in sync.

#import "../utils/typography.typ": font-icons

// glyph name -> (codepoint, ink width in 1/1000 em). Generated from the
// vendored font by data/generate-nerd-glyphs.py; keys are the font's own
// glyph names, which are the cheat-sheet names minus their "nf-" prefix.
//
// The widths are the reason this file needs data at all. Nerd Font packs its
// icons into one 0.6 em cell but draws them up to 1.2 em wide, letting the
// ink hang past the advance — harmless in a terminal, where the next cell is
// empty, and a collision here, where the next thing is a word. Boxing each
// glyph to its true ink width is what stops #icon("git") from landing on top
// of the following letter.
#let _glyphs = json("../data/nerd-glyphs.json")

// benou's house set: short names for the icons the components reach for,
// each pointing at the cheat-sheet name it resolves to. Outline variants are
// preferred throughout — the set then reads as one stroke weight, and the
// callouts' "hollow informs, filled insists" grammar depends on having
// outline/filled pairs available (information_outline vs information).
#let icons = (
  // callouts
  "note"     : "nf-md-information_outline",
  "info"     : "nf-md-information_outline",
  "important": "nf-md-information",
  "tip"      : "nf-md-lightbulb_outline",
  "idea"     : "nf-md-lightbulb_on_outline",
  "warning"  : "nf-md-alert_outline",

  // status
  "check"     : "nf-md-check",
  "cross"     : "nf-md-close",
  "pending"   : "nf-md-clock_outline",
  "blocked"   : "nf-md-cancel",
  "question"  : "nf-md-help_circle_outline",
  "star"      : "nf-md-star",
  "star-empty": "nf-md-star_outline",
  "flag"      : "nf-md-flag_outline",
  "bullet"    : "nf-md-circle_medium",
  "plus"      : "nf-md-plus",
  "minus"     : "nf-md-minus",

  // documents
  "file"    : "nf-md-file_document_outline",
  "files"   : "nf-md-file_document_multiple_outline",
  "folder"  : "nf-md-folder_outline",
  "book"    : "nf-md-book_open_outline",
  "pdf"     : "nf-md-file_pdf_box",
  "print"   : "nf-md-printer_outline",
  "attach"  : "nf-md-paperclip",
  "pencil"  : "nf-md-pencil_outline",
  "quote"   : "nf-md-format_quote_close",
  "search"  : "nf-md-magnify",
  "table"   : "nf-md-table",
  "chart"   : "nf-md-chart_line",
  "image"   : "nf-md-image_outline",
  "link"    : "nf-md-link_variant",
  "calendar": "nf-md-calendar_blank_outline",
  "clock"   : "nf-md-clock_outline",

  // contact
  "mail"    : "nf-md-email_outline",
  "phone"   : "nf-md-phone_outline",
  "web"     : "nf-md-web",
  "location": "nf-md-map_marker_outline",
  "person"  : "nf-md-account_outline",
  "company" : "nf-md-office_building_outline",

  // engineering
  "git"     : "nf-md-git",
  "branch"  : "nf-md-source_branch",
  "commit"  : "nf-md-source_commit",
  "tag"     : "nf-md-tag_outline",
  "terminal": "nf-md-console",
  "code"    : "nf-md-code_tags",
  "bug"     : "nf-md-bug_outline",
  "package" : "nf-md-package_variant_closed",
  "database": "nf-md-database_outline",
  "cloud"   : "nf-md-cloud_outline",
  "lock"    : "nf-md-lock_outline",
  "key"     : "nf-md-key_outline",
  "gear"    : "nf-md-cog_outline",
  "shield"  : "nf-md-shield_outline",

  // business
  "invoice"  : "nf-md-receipt_outline",
  "money"    : "nf-md-wallet_outline",
  "euro"     : "nf-md-currency_eur",
  "legal"    : "nf-md-scale_balance",
  "handshake": "nf-md-handshake_outline",
  "briefcase": "nf-md-briefcase_outline",

  // arrows and motion
  "arrow-right": "nf-md-arrow_right",
  "arrow-left" : "nf-md-arrow_left",
  "arrow-up"   : "nf-md-arrow_up",
  "arrow-down" : "nf-md-arrow_down",
  "chevron"    : "nf-md-chevron_right",
  "sync"       : "nf-md-sync",
  "history"    : "nf-md-history",
  "download"   : "nf-md-download_outline",
  "upload"     : "nf-md-upload_outline",

  // misc
  "bell"   : "nf-md-bell_outline",
  "eye"    : "nf-md-eye_outline",
  "eye-off": "nf-md-eye_off_outline",
  "heart"  : "nf-md-heart_outline",
  "home"   : "nf-md-home_outline",
  "leaf"   : "nf-md-leaf",
)

// `size` is relative to the surrounding text unless given an absolute length;
// the glyphs are drawn a touch small on the em, so 1.15 lands optically level
// with cap height rather than looking shrunken. `baseline` drops the glyph so
// its centre sits on the x-height axis instead of riding above it.
//
// `fallback: false` is deliberate: if the Nerd Font is ever missing, the icon
// must show up as a visible notdef box, not as some other font's idea of a
// private-use codepoint. A wrong glyph that looks intentional is worse than a
// blank one that does not.
#let icon(name, size: 1.15em, fill: auto, baseline: 0.1em) = {
  let key = icons.at(name, default: name).trim("nf-", at: start)
  let entry = _glyphs.at(key, default: none)
  if entry == none {
    panic(
      "unknown icon: "
        + name
        + " — expected a benou alias (see `icons`) or a Nerd Fonts name such "
        + "as nf-cod-warning, from https://www.nerdfonts.com/cheat-sheet",
    )
  }
  let (code, width) = entry
  let body = text(font: font-icons, size: size, fallback: false, str.from-unicode(code))
  box(
    width: width / 1000 * size,
    baseline: baseline,
    if fill == auto { body } else { text(fill: fill, body) },
  )
}
