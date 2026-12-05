// Code block and inline code utilities

#import "../utils/colors.typ": accent-palette, get-accent
#import "../utils/typography.typ": font-mono
#import "../utils/theme.typ": ground, ink, rule

#let _lang-aliases = (
  "csharp": "cs", "c-sharp": "cs",
  "golang": "go",
  "python3": "python", "py3": "python", "py": "python",
  "rs": "rust",
  "shell": "bash", "zsh": "bash",
  "dockerfile": "docker",
  "htm": "html",
  "yml": "yaml",
  "jsonc": "json",
  "mysql": "sql", "postgresql": "sql", "postgres": "sql", "sqlite": "sql", "plsql": "sql",
  "hs": "haskell",
  "fsharp": "f#", "f-sharp": "f#",
  "vbnet": "vb", "vb.net": "vb", "visual-basic": "vb",
  "typ": "typst",
  "make": "makefile",
  "pl": "perl",
  "rb": "ruby",
  "kt": "kotlin",
  "ps1": "powershell", "pwsh": "powershell",
  "objc": "objective-c", "objective_c": "objective-c",
  "tex": "latex",
  "md": "markdown",
  "ts": "typescript", "tsx": "typescript",
  "jsx": "javascript",
)

#let _resolve-lang(lang) = {
  if lang == none { return none }
  let key = lower(lang)
  _lang-aliases.at(key, default: key)
}

#let code-block(
  code,
  lang: none,
  caption: none,
  line-numbers: false,
  highlight-lines: (),
  accent: auto,
  background: ground.tint,
  font-size: 9pt,
  inset: 10pt,
  radius: 3pt,
) = {
  // The figure must stay outside the context block, so a trailing <lst:…>
  // label lands on the figure and @lst:… references resolve.
  let framed = context {
    let accent = if accent == auto { get-accent() } else { accent }
    let pal = accent-palette(accent)
    let resolved-lang = _resolve-lang(lang)
    // Fall back to a fenced block's own language when none is passed explicitly,
    // so line-numbers/highlight-lines keep highlighting a ```lang … ``` body.
    if resolved-lang == none and type(code) == content and code.at("lang", default: none) != none {
      resolved-lang = code.lang
    }

    let lines = if type(code) == str { code.split("\n") } else if type(code) == content and code.has("text") { code.text.split("\n") } else { (code,) }

    let body = {
      set align(left)
      set text(size: font-size, font: font-mono)
      if line-numbers or highlight-lines.len() > 0 {
        let num-width = if line-numbers { calc.max(2, str(lines.len()).len()) * 0.6em + 0.5em } else { 0pt }
        let cols = if line-numbers { (num-width, 1fr) } else { (1fr,) }
        table(
          columns: cols,
          column-gutter: if line-numbers { 0.8em } else { 0pt },
          row-gutter: 0pt,
          stroke: none,
          inset: (x: 0pt, y: 1pt),
          ..lines.enumerate().map(((i, ln)) => {
            let hl = highlight-lines.contains(i + 1)
            let bg = if hl { pal.tint } else { none }
            let code-cell = table.cell(fill: bg, { if resolved-lang != none { raw(ln, lang: resolved-lang) } else { raw(ln) } })
            if line-numbers {
              let num-cell = table.cell(fill: bg, align(right, text(fill: ink.quiet, str(i + 1))))
              (num-cell, code-cell)
            } else { (code-cell,) }
          }).flatten(),
        )
      } else {
        let raw-content = if type(code) == str {
          if resolved-lang != none { raw(code, lang: resolved-lang, block: true) } else { raw(code, block: true) }
        } else { code }
        raw-content
      }
    }

    block(
      width: 100%,
      fill: background,
      stroke: (left: rule.edge + pal.base),
      radius: radius,
      inset: inset,
      body,
    )
  }

  if caption != none {
    figure(framed, caption: caption, kind: raw)
  } else {
    framed
  }
}

#let icode(body) = {
  box(
    fill: ground.shade,
    inset: (x: 3pt, y: 1pt),
    radius: 2pt,
    text(size: 0.85em, font: font-mono, body),
  )
}
