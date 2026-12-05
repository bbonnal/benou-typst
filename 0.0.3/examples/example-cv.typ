#import "../lib.typ": cv, cv-entry, cv-sub-entry, cv-skill-group, cv-language

#show: cv.with(
  name: "Alice Dupont",
  email: "alice.dupont@example.com",
  phone: "+41 79 123 45 67",
  address: "rue de l'Industrie 12, 2000 Neuchâtel",
  extra-info: "Suisse, 15.03.1992",
  lang: "fr",
)

= Formation

#cv-entry(
  title: "Master en Génie Mécanique ; Moyenne : 5.35/6",
  organization: "EPFL",
  location: "Lausanne, Suisse",
  start-date: "Septembre 2016",
)
#cv-entry(
  title: "Bachelor en Génie Mécanique",
  organization: "EPFL",
  location: "Lausanne, Suisse",
  start-date: "Juillet 2014",
)

= Expérience Professionnelle

#cv-entry(
  title: "Ingénieure en simulation et calcul de structures",
  organization: "Mecalix SA",
  location: "Bienne, Suisse",
  start-date: "Mars 2022",
  end-date: "Présent",
  description: [
    - Simulation par éléments finis de composants horlogers et de dispositifs médicaux sous contraintes statiques et dynamiques.
    - Développement d'outils d'automatisation en Python pour le post-traitement des résultats FEA.
  ],
)

#cv-entry(
  title: "Ingénieure en conception mécanique",
  organization: "Orbisys SA",
  location: "Yverdon, Suisse",
  start-date: "Sept. 2019",
  end-date: "Fév. 2022",
  description: [
    - Conception de modules optiques pour des instruments de mesure industriels (SolidWorks, tolérancements).
    - Réalisation de prototypes fonctionnels et suivi de sous-traitants pour la fabrication de pièces en série.
    - Rédaction de la documentation technique et des rapports de validation.
  ],
)

#cv-entry(
  title: "Assistante de recherche",
  organization: "LMTS, EPFL",
  location: "Lausanne, Suisse",
  start-date: "Fév. 2017",
  end-date: "Août 2019",
  description: [
    - Développement de micro-actionneurs en polymères souples pour des applications de robotique molle.
    - Caractérisation mécanique et électromécanique de membranes en élastomère diélectrique.
  ],
)

#cv-entry(
  title: "Stagiaire en bureau d'études",
  organization: "Renault Sport Racing",
  location: "Viry-Châtillon, France",
  start-date: "Mars 2016",
  end-date: "Août 2016",
  description: [
    - Optimisation topologique de supports moteur en aluminium pour la réduction de masse.
    - Mise en plan et suivi de fabrication additive (SLM) des pièces optimisées.
  ],
)

#cv-entry(
  title: "Assistante pour les TP de Mécanique des Structures",
  organization: "EPFL",
  location: "Lausanne, Suisse",
  start-date: "Fév. 2015",
  end-date: "Juin 2016",
  description: [
    - Supervision des étudiants de 2#super[e] et 3#super[e] année. Correction et évaluation de leurs rapports de laboratoire.
  ],
)

#cv-entry(
  title: "Stagiaire en conception mécanique",
  organization: "Stäubli Robotics",
  location: "Faverges, France",
  start-date: "Juillet 2014",
  end-date: "Août 2014",
  description: [
    - Conception d'un banc de test pour la validation de roulements à billes dans les axes de robots industriels.
  ],
)

= Expériences Personnelles

#cv-entry(
  title: "Bénévole, encadrement d'ateliers de fabrication numérique",
  organization: "FabLab Neuchâtel",
  location: "Neuchâtel",
  start-date: "Sept. 2020",
  end-date: "Présent",
)

#cv-entry(
  title: "Compétition de véhicules solaires, responsable structure",
  organization: "Solar EPFL Racing",
  location: "Lausanne",
  start-date: "Oct. 2015",
  end-date: "Août 2016",
)

#cv-entry(
  title: "Projet de robot marcheur bio-inspiré, concours Eurobot",
  organization: "Robotique EPFL",
  location: "Lausanne",
  start-date: "Sept. 2013",
  end-date: "Juin 2014",
)

= Langues, Compétences et Intérêts

#cv-skill-group("Langues", "Français (langue maternelle)", "Anglais (courant)", "Allemand (intermédiaire)")

*Compétences :*
- CAO et simulation (SolidWorks, CATIA V5, ANSYS, Abaqus, Fusion 360)
- Programmation scientifique (Python, Matlab, Julia, C++)
- Fabrication et prototypage (usinage conventionnel et CNC, impression 3D, découpe laser)
- Métrologie dimensionnelle (MMT, bras de mesure, rugosimètre)

#cv-skill-group("Intérêts", "Escalade et alpinisme", "Céramique", "Projets open-source")
