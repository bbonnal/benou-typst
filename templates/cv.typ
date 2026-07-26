// Build: benou compile <this-file>   (injects git provenance)
#import "@local/benou:{{VERSION}}": *

#show: cv.with(
  id: toml(".benou-id"),  // frozen identity: type, code, year, uid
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
