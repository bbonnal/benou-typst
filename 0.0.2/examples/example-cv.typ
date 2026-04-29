#import "../lib.typ": cv, cv-entry, cv-skill-group, cv-language

#show: cv.with(
  name: "Benjamin Bonnal",
  title: "Metrology Engineer & Software Developer",
  photo: read("../assets/placeholder-photo.jpg", encoding: none),
  email: "benjamin.bonnal@petitpierre.ch",
  phone: "+41 79 123 45 67",
  address: "Lausanne, Switzerland",
  website: "benou.ch",
  linkedin: "benjaminbonnal",
  github: "benguru",
)

= Professional Experience

#cv-entry(
  title: "Managing Director & Lead Engineer",
  organization: "Benou SA",
  location: "Renens, Switzerland",
  start-date: "2020",
  end-date: "Present",
  description: [
    - Founded and lead a metrology consultancy specializing in precision measurement systems
    - Developed calibration management software (C\#, .NET) used by 15+ industrial clients
    - Designed automated test systems for temperature, pressure, and dimensional measurements
    - Achieved ISO 17025 accreditation for the calibration laboratory
  ],
)

#cv-entry(
  title: "Metrology Engineer",
  organization: "Petitpierre SA",
  location: "Renens, Switzerland",
  start-date: "2016",
  end-date: "2020",
  description: [
    - Managed calibration laboratory operations and quality system
    - Developed measurement uncertainty budgets for critical processes
    - Implemented statistical process control across manufacturing lines
  ],
)

#cv-entry(
  title: "R&D Engineer",
  organization: "METAS",
  location: "Bern, Switzerland",
  start-date: "2014",
  end-date: "2016",
  description: [
    - Contributed to national measurement standards development
    - Published 3 peer-reviewed papers on precision thermometry
  ],
)

= Education

#cv-entry(
  title: "MSc in Microengineering",
  organization: "EPFL",
  location: "Lausanne, Switzerland",
  start-date: "2012",
  end-date: "2014",
  description: [Specialization in precision instruments and metrology. Thesis on MEMS-based temperature sensors.],
)

#cv-entry(
  title: "BSc in Mechanical Engineering",
  organization: "HEIG-VD",
  location: "Yverdon, Switzerland",
  start-date: "2009",
  end-date: "2012",
)

= Technical Skills

#cv-skill-group("Programming", "C#", "Python", "Embedded C")
#cv-skill-group("Conception", "Solidworks", "Kicad", "Altium Designer")
#cv-skill-group("Development", "Linux", "Docker")
#cv-skill-group("Prototyping", "Electronic soldering")

#grid(
  columns: (1fr, 1fr),
  column-gutter: 1.5em,
  [
    = Languages

    #cv-language("French", "Native")
    #cv-language("English", "Fluent", detail: "C1")
    #cv-language("German", "Intermediate", detail: "B1")
  ],
  [
    = Hobbies

    - Hiking & trail running
    - Electronics prototyping
    - Photography
    - Open-source software
  ],
)
