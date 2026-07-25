// Build: benou compile <this-file>   (injects git provenance)
#import "@local/benou:{{VERSION}}": letter

#show: letter.with(
  uid: "{{UID}}",      // unique ID, generated once by `benou new` (never edit)
  code: "{{CODE}}",    // ID prefix (default BENOU; set with `benou new -c CODE`)
  sender-name: "{{AUTHOR}}",
  sender-address: [Street 1 \ 1000 City],
  sender-email: none,
  recipient-name: [Recipient Name],
  recipient-address: [Organization \ Street \ City],
  city: none,          // place before the date: "Renens, le 17 juillet 2026"
  // date: auto — prints this file's last-commit date when built with benou
  subject: [Subject line],
  salutation: [Dear …,],
  closing: [Yours sincerely,],
  signer-name: "{{AUTHOR}}",
  lang: "en",          // "en", "fr", "de"
)

Letter body.
