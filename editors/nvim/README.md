# Writing benou documents in neovim

One file to install, three things to know. After setup you get, in any
`.typ` buffer:

- **Completion, diagnostics, goto-definition** into the package, and
  `typstyle` formatting — via the [tinymist] language server.
- **`<leader>tv`** — live preview in your browser with *bidirectional* cursor
  sync: the preview follows your cursor, and clicking the preview jumps the
  editor to that spot. Rebuilds on every keystroke; no `benou` CLI involved.
- **`<leader>tc`** — build the real, git-stamped PDF of the current buffer
  via `benou compile` (async; result lands next to the file).
- **Template snippets** — type `fig`, `grid`, `sub`, `subl`, `sch`, `schg`,
  `tab`, `kv`, `eq`, `note`, `warn`, `tip`, `imp`, `icon`, `code`, `ic`, `qty`,
  `split`, `bib` and expand.

`benou watch <file>.typ` complements this: the browser preview is for
writing; the `benou` CLI produces the real PDF with the git stamp injected.

[tinymist]: https://github.com/Myriad-Dreamin/tinymist

## Setup

Prerequisites: neovim ≥ 0.11 with [lazy.nvim] (a stock [LazyVim] or kickstart
config qualifies), and the `tinymist` binary:

```sh
# Arch:
pacman -S tinymist
# or via mason inside neovim:
:MasonInstall tinymist
# or grab a release binary and put it on PATH:
#   https://github.com/Myriad-Dreamin/tinymist/releases
```

Then copy (or symlink) the kit into your config and restart neovim:

```sh
ln -s ~/.local/share/typst/packages/local/benou/editors/nvim/benou-typst.lua \
      ~/.config/nvim/lua/plugins/
```

That's it. Open any `.typ` file and hit `<leader>tv`.

[lazy.nvim]: https://github.com/folke/lazy.nvim
[LazyVim]: https://www.lazyvim.org

Notes:

- **LazyVim users**: LazyVim also ships a `lang.typst` extra. Either works;
  don't enable both LSP setups at once (this kit's file is self-sufficient —
  it also wires the snippets, which the extra doesn't).
- **First preview launch** downloads `websocat` automatically (typst-preview
  dependency). On a locked-down machine, install it yourself and it is picked
  up from PATH.

## Using it

| Key / prefix | What it does |
|---|---|
| `<leader>tv` | Toggle the live browser preview of the current document |
| `<leader>tp` | Pin this file as "main" — needed for `@fig:`/`@eq:` label completion across saves; do it once per session per document |
| `<leader>tc` | Save + `benou compile` the current file (git-stamped PDF) |
| `gq` / `vim.lsp.buf.format` | Format with typstyle |
| `fig`⇥ | Captioned figure block, label included |
| `grid`⇥ | Two-panel figure grid with auto-lettered subfigures |
| `sub`⇥ / `subl`⇥ | Extra grid cell / labelled grid cell (referenceable as `@fig:x-a`) |
| `sch`⇥ / `schg`⇥ | Schematic figure / two-panel schematic grid — `schematic()` holds 1px strokes at one weight; `scale()` cannot |
| `tab`⇥ | Numbered `styled-table` |
| `kv`⇥ | Instrument/part/operator/conditions block |
| `eq`⇥ | Numbered display equation with label |
| `note`⇥ / `warn`⇥ | Callouts |
| `icon`⇥ | Icon glyph, name picked from a choice list |
| `code`⇥ / `ic`⇥ | Captioned listing / inline code chip |
| `qty`⇥ | SI quantity |
| `split`⇥ | Wide split-table with status colours |
| `bib`⇥ | Bibliography block |

Snippets load through LuaSnip automatically when present. **blink.cmp** (or
plain `vim.snippet`) users instead add the folder to the snippets source, e.g.:

```lua
-- blink.cmp opts:
sources = {
  providers = {
    snippets = {
      opts = {
        search_paths = {
          vim.fn.expand("~/.local/share/typst/packages/local/benou/editors/snippets"),
        },
      },
    },
  },
},
```

(The snippets are standard VSCode-format JSON in `editors/snippets/` — any
engine that reads that format can load them.)

## How this coexists with the `benou` CLI

The preview compiles through tinymist without the git `--input`s that
`benou` injects, so the git stamp simply doesn't show in the preview
(the template defaults it away when the inputs are absent). Real PDFs come
from `benou compile <file>.typ` or `<leader>tc` — the kit sets
`exportPdf = "never"` so the LSP never writes PDFs behind your back. That
split is deliberate: the only paths that produce a PDF go through `benou`,
so every PDF on disk is traceable to a commit.

## Troubleshooting

- **`@fig:` completion shows nothing** — pin the file first (`<leader>tp`);
  tinymist needs to know which file is the compilation root.
- **Snippets don't expand** — check the package path:
  `:lua print(vim.fn.isdirectory(vim.fn.expand("~/.local/share/typst/packages/local/benou/editors/snippets")))`
  should print `1`. If the package lives elsewhere, set
  `vim.g.benou_snippets_dir` before lazy.nvim loads the spec.
- **Slow/laggy preview on battery** — the preview recompiles on type; close
  it (`<leader>tv`) and rely on `benou watch` (rebuilds on save only).
- **`:checkhealth vim.lsp` shows no tinymist** — the binary isn't on PATH;
  install via pacman, mason, or a release binary (see Setup).
