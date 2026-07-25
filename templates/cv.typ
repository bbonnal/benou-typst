// Build: benou compile <this-file>   (injects git provenance)
#import "@local/benou:{{VERSION}}": cv, cv-entry, cv-skill-group, cv-language

#show: cv.with(
  uid: "{{UID}}",      // unique ID, generated once by `benou new` (never edit)
  code: "{{CODE}}",    // ID prefix (default BENOU; set with `benou new -c CODE`)
  name: "{{AUTHOR}}",
  title: "Job Title",
  email: "you@example.org",
  phone: none,
  address: "City, Country",
)

= Experience

#cv-entry(
  title: "Role",
  organization: "Company",
  location: "City",
  start-date: "2020",
  end-date: "Present",
  description: [
    - Achievement
  ],
)

= Skills

#cv-skill-group("Languages", "Python", "Rust")

= Languages

#cv-language("English", "Fluent", detail: "C1")
