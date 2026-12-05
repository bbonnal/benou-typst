// NEW IN 0.0.3 — the report layout speaks fr/de, like the letter and invoice.
//
// `lang:` always reached `set text(lang:)`, and the letter and invoice always
// spelled their own labels out in three languages. The report did not: a French
// document printed "Revision History", "Table of Contents" and "Table 1" over
// French prose. Every word benou prints on its own behalf is now translated,
// and the words typst owns follow the same `lang:`.
//
// Compile this and compare it with example-appendices.typ, which is the same
// machinery in English.

#import "../lib.typ": *

#show: report.with(
  title: "Qualification thermique du boîtier BN-400",
  doc-type: "Documentation",
  author: "Benou",
  code: "BENOU",
  uid: "FR4NC1",
  date: datetime(year: 2026, month: 9, day: 11),
  lang: "fr",                 // ← the only line that differs from an English report
  heading-numbering: "1.1",
  toc: true,
  list-of-figures: true,
  list-of-tables: true,
  disclaimer: true,
  not-for-publication: true,
  approval: (
    (role: "Rédigé par", name: "B. Bonnal", date: "2026-09-04"),
    (role: "Approuvé par", name: "M. Dupont"),
  ),
  revision-history: (
    (rev: "1.0", date: "2026-09-11", author: "BB", description: "Première version"),
  ),
)

= Méthode

Ce que benou traduit ici, sans que le document ait à le demander :

- les titres du préambule — #emph[Historique des révisions], #emph[Approbation],
  #emph[Table des matières], #emph[Table des figures], #emph[Liste des tableaux] ;
- les en-têtes du tableau des révisions — Rév. / Date / Auteur / Description ;
- les colonnes du bloc de signature — Fonction / Nom / Date / Signature ;
- la mention #emph[Diffusion restreinte] en pied de page et l'avis de la page de
  titre ;
- le titre #emph[AVERTISSEMENT] de la clause de non-responsabilité, en dernière
  page ;
- le mot #emph[Annexe] devant les annexes.

= Ce que typst traduit de son côté

Le supplément d'une figure ou d'un tableau vient de typst, à partir du même
`lang:` — d'où #emph[Tableau] et non #emph[Table] sous @tab:mesures, et
#emph[Fig.] sous @fig:banc. La version 0.0.2 forçait le mot anglais et cassait
justement cela.

#fig(rect(width: 5cm, height: 2.5cm), caption: [Le banc d'essai instrumenté.]) <fig:banc>

#styled-table(
  header: ([Voie], [Limite], [Unité]),
  caption: [Limites d'acceptation.],
  [Cœur], [85], [°C],
  [Surface], [60], [°C],
) <tab:mesures>

= Ajouter une langue

Une langue de plus est une entrée de plus dans `utils/i18n.typ`, avec les mêmes
clés. Une clé absente retombe sur l'anglais au lieu de faire échouer la
compilation, donc une traduction partielle compile quand même.

Un document peut aussi utiliser la table pour ses propres titres :
#emph[#context t-auto("appendix")] rend le mot dans la langue courante.

#show: appendix

= Données brutes

Le titre ci-dessus se lit « Annexe A » : le mot suit `lang:` comme le reste.

#fig(rect(width: 4cm, height: 2cm), caption: [Relevé complet.]) <fig:releve>
