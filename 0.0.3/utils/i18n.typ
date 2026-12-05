// Built-in strings, in the three languages the layouts already claim to speak.
//
// `lang:` reached `set text(lang:)` from the start, and the letter and invoice
// spelled their own labels out in en/fr/de — but the report's chrome stayed
// English whatever the document said, so a French report printed "Revision
// History" over a French body. Everything either layout prints on its own
// behalf now comes from here.
//
// Typst localises what it owns (outline entries, bibliography headings, and the
// "Figure"/"Tableau"/"Tabelle" supplement on a figure) from the same `lang:`, so
// this table only has to cover benou's own words.
//
// Adding a language is one entry with the same keys; anything missing falls
// back to English rather than failing, so a partial translation still builds.

#let strings = (
  en: (
    // front matter
    revision-history: "Revision History",
    introduction: "Introduction",
    contents: "Table of Contents",
    list-of-figures: "List of Figures",
    list-of-tables: "List of Tables",
    list-of-listings: "List of Listings",
    approval: "Approval",
    open-points: "Open Points",
    // revision-history table
    rev: "Rev.",
    date: "Date",
    author: "Author",
    description: "Description",
    build: "Build",
    // sign-off table
    role: "Role",
    name: "Name",
    signature: "Signature",
    // title-page notices
    not-for-publication: "Not For Publication",
    internal-only: "Important notice:",
    internal-only-body: "this document is for internal use only and is not intended for distribution to the public.",
    deprecated: "THIS DOCUMENT IS DEPRECATED",
    deprecated-since: "SINCE",
    superseded: "THIS DOCUMENT IS SUPERSEDED",
    superseded-by: "BY",
    reference-only: "FOR REFERENCE ONLY.",
    // back matter
    disclaimer: "DISCLAIMER",
    // The built-in disclaimer, one string per paragraph. Replace the whole
    // notice per document by passing content to `disclaimer:` instead of `true`.
    disclaimer-body: (
      "The views, opinions and recommendations in this document are those of its authors and do not necessarily reflect the position of any organisation or project they are associated with.",
      "It describes the authors' understanding at the time of the build referenced in the footer. Content may be incomplete or superseded, and may change without notice.",
      "Nothing here is professional advice, and no one is obliged to act on the opinions, estimates or findings it contains.",
    ),
    // structure
    appendix: "Appendix",
    by: "by",
    page: "page",
    none-open: "No open points.",
  ),
  fr: (
    revision-history: "Historique des révisions",
    introduction: "Introduction",
    contents: "Table des matières",
    list-of-figures: "Table des figures",
    list-of-tables: "Liste des tableaux",
    list-of-listings: "Liste des listings",
    approval: "Approbation",
    open-points: "Points ouverts",
    rev: "Rév.",
    date: "Date",
    author: "Auteur",
    description: "Description",
    build: "Build",
    role: "Fonction",
    name: "Nom",
    signature: "Signature",
    not-for-publication: "Diffusion restreinte",
    internal-only: "Avis important :",
    internal-only-body: "ce document est à usage interne uniquement et n'est pas destiné à être diffusé au public.",
    deprecated: "CE DOCUMENT EST OBSOLÈTE",
    deprecated-since: "DEPUIS",
    superseded: "CE DOCUMENT EST REMPLACÉ",
    superseded-by: "PAR",
    reference-only: "À TITRE DE RÉFÉRENCE UNIQUEMENT.",
    disclaimer: "AVERTISSEMENT",
    disclaimer-body: (
      "Les opinions, avis et recommandations exprimés dans ce document sont ceux de ses auteurs et ne reflètent pas nécessairement la position d'une organisation ou d'un projet auxquels ils seraient associés.",
      "Il décrit la compréhension qu'en avaient les auteurs au moment de la compilation référencée en pied de page. Son contenu peut être incomplet ou caduc, et peut changer sans préavis.",
      "Rien de ce qui précède ne constitue un avis professionnel, et nul n'est tenu d'agir sur la base des opinions, estimations ou conclusions qu'il contient.",
    ),
    appendix: "Annexe",
    by: "par",
    page: "page",
    none-open: "Aucun point ouvert.",
  ),
  de: (
    revision-history: "Änderungsverzeichnis",
    introduction: "Einleitung",
    contents: "Inhaltsverzeichnis",
    list-of-figures: "Abbildungsverzeichnis",
    list-of-tables: "Tabellenverzeichnis",
    list-of-listings: "Listingverzeichnis",
    approval: "Freigabe",
    open-points: "Offene Punkte",
    rev: "Rev.",
    date: "Datum",
    author: "Autor",
    description: "Beschreibung",
    build: "Build",
    role: "Funktion",
    name: "Name",
    signature: "Unterschrift",
    not-for-publication: "Nur für den internen Gebrauch",
    internal-only: "Wichtiger Hinweis:",
    internal-only-body: "dieses Dokument ist nur für den internen Gebrauch bestimmt und nicht zur Weitergabe an die Öffentlichkeit vorgesehen.",
    deprecated: "DIESES DOKUMENT IST VERALTET",
    deprecated-since: "SEIT",
    superseded: "DIESES DOKUMENT WURDE ERSETZT",
    superseded-by: "DURCH",
    reference-only: "NUR ZU REFERENZZWECKEN.",
    disclaimer: "HAFTUNGSAUSSCHLUSS",
    disclaimer-body: (
      "Die in diesem Dokument geäußerten Ansichten, Meinungen und Empfehlungen sind die seiner Autoren und geben nicht notwendigerweise die Position einer Organisation oder eines Projekts wieder, mit denen sie verbunden sind.",
      "Es beschreibt den Kenntnisstand der Autoren zum Zeitpunkt des in der Fußzeile genannten Builds. Der Inhalt kann unvollständig oder überholt sein und sich ohne Ankündigung ändern.",
      "Nichts davon ist eine professionelle Beratung, und niemand ist verpflichtet, aufgrund der darin enthaltenen Meinungen, Schätzungen oder Feststellungen zu handeln.",
    ),
    appendix: "Anhang",
    by: "von",
    page: "Seite",
    none-open: "Keine offenen Punkte.",
  ),
)

// One string. An unknown language or a key a translation has not filled in
// falls back to English, so neither can break a build.
#let t(lang, key) = {
  let table = strings.at(lang, default: strings.en)
  table.at(key, default: strings.en.at(key))
}

// The same, for a component that is not told the language and has to read it
// off the surrounding text. Only valid inside a context block.
#let t-auto(key) = t(text.lang, key)
