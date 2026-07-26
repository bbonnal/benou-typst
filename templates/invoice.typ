// Build: benou compile <this-file>   (injects git provenance)
#import "@local/benou:{{VERSION}}": *

#show: invoice.with(
  id: toml(".benou-id"),  // frozen identity: invoice or quote, code, year, uid
  // date: auto — prints this file's last-commit date when built with benou
  due-date: none,
  sender-name: "{{AUTHOR}}",
  sender-address: [Street 1 \ 1000 City],
  iban: none,
  bank: none,
  vat-number: none,
  recipient-name: [Client Name],
  recipient-address: [Street \ City],
  items: (
    (
      description: [Service description],
      quantity: 1,
      unit: "h",
      unit-price: 150.00,
    ),
  ),
  currency: "CHF",
  vat-rate: 8.1,
  rounding: 0.05,
  payment-terms: [Net 30 days.],
  lang: "en",          // "en", "fr", "de"
)
