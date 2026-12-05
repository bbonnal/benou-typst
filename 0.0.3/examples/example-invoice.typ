#import "../lib.typ": invoice

#show: invoice.with(
  kind: "invoice",
  // Loose ID fields because this is a standalone example file; a scaffolded
  // invoice uses `id: toml(".benou-id")` instead (see example-report.typ).
  uid: "M4TWR8",
  date: datetime(year: 2026, month: 4, day: 28),
  due-date: datetime(year: 2026, month: 5, day: 28),
  reference: "PO-AC-2026-118",
  sender-name: "Benou SA",
  sender-address: [Rue de l'Industrie 12 \ 1020 Renens, Switzerland],
  sender-phone: "+41 21 123 45 67",
  sender-email: "info@benou.ch",
  sender-url: "www.benou.ch",
  iban: "CH93 0076 2011 6238 5295 7",
  bank: "Banque Cantonale Vaudoise",
  bic: "BCVLCH2LXXX",
  vat-number: "CHE-123.456.789 TVA",
  recipient-name: [ACME Corporation],
  recipient-address: [Attn: Dr. Marie Dupont \ Avenue de la Gare 8 \ 1003 Lausanne \ Switzerland],
  recipient-vat: "CHE-987.654.321 TVA",
  items: (
    (
      description: [Temperature sensor calibration — Pt100 Class A],
      detail: [Calibration at 5 points (-20°C, 0°C, 50°C, 100°C, 200°C), COFRAC-traceable reference, certificate included],
      quantity: 12,
      unit: "pcs",
      unit-price: 185.00,
    ),
    (
      description: [Humidity sensor calibration — capacitive],
      detail: [3-point calibration (30%RH, 50%RH, 80%RH)],
      quantity: 4,
      unit: "pcs",
      unit-price: 220.00,
    ),
    (
      description: [On-site measurement system audit],
      detail: [Including travel, measurement uncertainty review, and written report],
      quantity: 1,
      unit: "lot",
      unit-price: 1800.00,
    ),
    (
      description: [Calibration certificates — express processing],
      detail: [48h turnaround surcharge],
      quantity: 16,
      unit: "pcs",
      unit-price: 25.00,
      discount: 0.10,
    ),
    (
      description: [Annual calibration management subscription],
      detail: [Software license, recall scheduling, certificate archive for 12 months],
      quantity: 1,
      unit: "year",
      unit-price: 950.00,
    ),
  ),
  currency: "CHF",
  vat-rate: 8.1,
  payment-terms: [Net 30 days. Please reference invoice number 2026-0042 with your payment.],
  notes: [
    This invoice is based on quotation Q-2026-0038 dated 15.03.2026.
    All calibrations performed according to ISO/IEC 17025:2017.
    Prices in CHF, VAT included where applicable.
  ],
  quoted-invoice: "Q-2026-0038",
  lang: "en",
)

As per our quotation Q-2026-0038 and your purchase order PO-AC-2026-118, please find below the details of services rendered during April 2026.
