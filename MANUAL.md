# benou — the manual

I wrote this right after coming back to benou cold and making a document
from scratch, noting every pothole on the way down. If you're reading this,
you're probably me, you've forgotten everything again, and you need a PDF by
tonight. Follow the steps in order; the potholes are marked.

The one sentence to trust before anything else: **benou is my five-layout
Typst setup plus a `benou` command that wraps `typst` so that every PDF
carries the git commit it was built from.** Everything below follows from
that sentence.

## 0. Check the machinery still runs

Type `benou`. You should get a usage screen.

- Nothing happens? The real script lives inside the Typst package at
  `~/.local/share/typst/packages/local/benou/benou`. What's on PATH is a
  shim: `~/.local/bin/benou` is a symlink into `~/Dotfiles/.local/bin/benou`,
  which execs the package script. Relink whichever end broke.
- `typst` itself must be installed. Documents pin the *package* version
  (`@local/benou:0.0.2` in their import line), not the compiler, so a newer
  typst is usually fine.
- There are two built-in reference texts: `benou manual` prints this file,
  and `benou cheatsheet` prints the authoring reference — every layout and
  component with copy-paste syntax. This manual is the *why, and in what
  order*; the cheatsheet is the *what to type*. I keep the cheatsheet open
  in a second terminal the whole time I write.

## 1. Create the document

```sh
benou new report thermal-test
```

Layouts: `report`, `slides`, `letter`, `cv`, `invoice`. You get one
directory per document, prefixed with its layout so a folder of documents
sorts by type:

```
report-thermal-test/
├── thermal-test.typ        ← write here
├── .gitignore              ← just "out/"
├── assets/
│   ├── figures/            ← anything you EMBED   (svg, pdf, png, jpg)
│   ├── data/               ← anything you PARSE   (csv, json, toml)
│   └── bib/
│       ├── refs.yml        ← anything you CITE    (Hayagriva format)
│       └── papers/         ← the cited PDFs, one per entry, <citekey>.pdf
└── out/                    ← every build product (gitignored)
```

Two things that surprised me here:

- **A git repository appeared** (I scaffolded outside one; it ran
  `git init` and made an initial commit by itself). That's deliberate: the
  entire provenance system is git-based, so a document gets a repo from
  birth. Scaffolding inside an existing repo just joins that repo instead.
- Letters, CVs and invoices get a leaner tree — only `assets/` and `out/`,
  no `bib/` or `data/`. Not broken, just honest about what a letter needs.

## 2. Write, with live preview

```sh
cd report-thermal-test
benou watch
```

**Pothole #1:** I first ran `benou watch` from the *parent* directory and
got `no .typ file here — pass one, or cd into a document directory`. The
commands are designed to run **inside** the document directory, where they
need no arguments at all — they find the single `.typ` and build it. From
outside, pass the path: `benou compile report-thermal-test/thermal-test.typ`.

The PDF lands in `out/thermal-test.pdf`.

**Pothole #2:** I went looking for the PDF in the git history. It isn't
there and never will be — `out/` is gitignored. PDFs are *rebuilt from
commits*, not stored. That's the whole point.

Note what `watch` prints at startup: the git info in the stamp is frozen
when the watcher starts. Iterate as long as you like, but run a final
`benou compile` when you're done, or the footer lies about the hash.

(If the nvim kit is still wired: `<leader>tv` live preview, `<leader>tc`
stamped build. If not, `benou watch` plus any PDF viewer does the job.)

## 3. File assets by role, not by format

The filing rule is one question: **what does the document *do* with the
file?** Embed it → `figures/`. Parse it → `data/`. Cite it → `bib/`.
It is *not* vector-vs-raster — the file extension already knows that, and
I never remember whether a given chart was an SVG or a PDF anyway.

```typst
#fig(image("assets/figures/setup.svg"), caption: [Test setup])

#let rows = csv("assets/data/results.csv")
#styled-table(header: rows.first(), ..rows.slice(1).flatten())
```

Citing was three potholes in one:

1. `refs.yml` is **Hayagriva**, Typst's own YAML bibliography format —
   *not* BibTeX. I spent ten minutes writing a `.bib` entry before looking
   at the file. A commented example entry is already in there; copy it.
2. My first `@knuth1984` failed the whole build with
   `error: label '<knuth1984>' does not exist in the document` — an error
   that never says the word "bibliography". What it actually means: the
   `#bibliography("assets/bib/refs.yml")` line at the bottom of the
   template is still commented out (or the key isn't in `refs.yml` yet).
   Uncomment it and add the entry; the same error covers both mistakes.
3. Cite with `@knuth1984`, and file the actual paper as
   `assets/bib/papers/knuth1984.pdf` — same key. `refs.yml` then doubles
   as the index of the PDF pile: any claim in the document traces to a
   local paper in one hop.

## 4. The date is "wrong" and there's a star on the hash

First build: the front page showed a date from weeks ago and the footer
said something like `a1b2c3d*`. Neither is a bug — this is the provenance
system, i.e. the reason benou exists:

- `date: auto` prints the date of the **last commit that touched the .typ
  file** — not today. A document doesn't get younger by being rebuilt; it
  gets younger by being changed *and committed*.
- The `*` after the hash means the working tree is dirty: the PDF does not
  correspond exactly to any commit. Untracked files count as dirty too — a
  new image you forgot to `git add` is an input, and an input git doesn't
  know about makes the build non-reproducible.
- Commit, rebuild: the star disappears, the date updates.
- With a clean tree, the same commit produces a **byte-identical PDF**,
  on any machine — fonts are vendored inside the package and passed via
  `--font-path` automatically.
- `pdfinfo out/thermal-test.pdf` → the Keywords field carries the doc-ID
  (built from the `code:` and `sequence:` arguments) and the full commit
  hash. A stray PDF found on a desktop years later can always be traced
  home, even with the footer hidden.

## 5. Turn off the DRAFT watermark

The report template starts with `draft: true`, which prints the watermark.
Flip it to `false` when the document stops being a draft. Check this
*before* releasing, not after printing.

## 6. Release

```sh
benou release
```

It refused me twice, both times correctly:

1. `release refused — working tree is dirty` — commit everything first.
   It lists exactly what's dirty.
2. `HEAD (a1b2c3d) carries no tag` — a release must be findable again,
   so tag it: `git tag v1.0`, then `benou release`. (`--allow-untagged`
   exists for the rare legitimate exception.)

The artifact is `out/thermal-test-v1.0.pdf` — the tag is baked into the
filename, so the deliverable stays self-identifying after it leaves the
directory. Release builds are also *hermetic*: system fonts are ignored
entirely (vendored + typst-embedded only), so the exact same bytes can be
regenerated from the tag on any machine. That's the contract: **a released
PDF is a pure function of a git tag.**

## 7. Things I did wrong so you don't have to

- Ran plain `typst compile` out of habit. It works — and produces an
  unstamped, untraceable PDF. Fine for a quick experiment, never for
  anything that leaves the machine. If a PDF matters, `benou` builds it.
- Searched git for a PDF (see Pothole #2). Outputs live in `out/`, period.
- Worried that old documents would break: they don't. Old documents pin
  their old package version (`@local/benou:0.0.1`) and keep compiling;
  the versions live side by side in the package directory.
- Tried to "fix" the date by rebuilding. Commit instead (see §4).

## 8. Finding a document again, later

The folder and the source file are named for the full ID —
`BENOU-26-X76CNE-TR-thermal-test` — and the same ID is printed on the PDF
(title page, and in `pdfinfo file.pdf | grep Keywords`). So the ID is the
thread from any stray PDF back to its source. The six-character middle part —
the *uid*, `X76CNE` — is the one piece that never changes (code, type and year
can drift; the uid can't), so it is the surest thing to search for.

`find` is always present, but two better tools are worth installing
(`pacman -S fd plocate`, then `sudo updatedb` once so plocate has an index):
`fd` is a fast, sane-default `find`, and `plocate` searches the whole disk from
a prebuilt index, instantly. (`fd` skips git-ignored paths, so it finds sources
but not the built PDFs under `out/`; add `-I` if you want those too. `find` and
`plocate` show everything.)

```sh
# by uid — the surest: unique, and it never changes
plocate X76CNE                            # whole machine, instant
fd X76CNE ~                               # live search under $HOME
find ~ -iname '*X76CNE*'                  # baseline, always installed

# by title
fd -i thermal ~

# by type — TR report · SL slides · LT letter · CV · IN invoice
fd -- -TR ~                               # every report (-- : the dash isn't a flag)

# by year, straight from the ID
fd BENOU-26- ~                            # everything created in 2026

# by when it was last edited (filesystem time, not the ID)
fd --changed-after 2026-01-01 -e typ ~
find ~ -name '*.typ' -newermt 2026-01-01  # baseline

# only have the PDF? read its ID off, then search for that
pdfinfo report.pdf | grep Keywords        # → BENOU-26-X76CNE-TR, git:…
```

## Command reference

| Command | What it does |
| --- | --- |
| `benou new <layout> [name]` | scaffold a document directory |
| `benou watch [file]` | rebuild on save; bare = the document in cwd |
| `benou compile [file]` | one-shot stamped build → `out/` |
| `benou release [file]` | clean tree + tag required, hermetic → `out/<name>-<tag>.pdf` |
| `benou <file>.typ` | shorthand for `benou compile <file>.typ` |
| `benou manual [--path]` | this file |
| `benou cheatsheet [--path]` | authoring reference: all layouts & components |
