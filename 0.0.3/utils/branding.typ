// The house identity: what a document says it belongs to when nothing says
// otherwise. Both values were duplicated across the layouts and the CLI before;
// a fork changes them here (and in `benou`'s own default, which has to agree
// because it names the scaffolded folder).

// First field of every document ID. `benou new -c CODE` overrides it per
// document; `benou:cmd_new` carries the same default for the folder name.
#let default-code = "BENOU"

// Title-page / letterhead logo. Read once here rather than in each layout.
#let default-logo = read("../assets/logo.pdf", encoding: none)
