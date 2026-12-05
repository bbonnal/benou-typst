#import "../lib.typ": letter

#show: letter.with(
  sender-name: "Benou SA",
  sender-address: [Rue de l'Industrie 12 \ 1020 Renens, Switzerland],
  sender-phone: "+41 21 123 45 67",
  sender-email: "info@benou.ch",
  recipient-name: [Dr. Marie Dupont],
  recipient-address: [ACME Corporation \ Avenue de la Gare 8 \ 1003 Lausanne \ Switzerland],
  subject: [Collaboration Proposal — Sensor Calibration Services],
  reference: "BN-2026-042",
  salutation: [Dear Dr. Dupont,],
  closing: [Yours sincerely,],
  signer-name: "Benjamin Bonnal",
  signer-title: "Managing Director",
  enclosures: (
    "Service catalog 2026",
    "Company presentation",
    "ISO 17025 accreditation certificate",
  ),
  cc: (
    "Pierre Martin, Head of Engineering",
  ),
  lang: "en",
)

Thank you for your interest in our sensor calibration services, as discussed during the Swiss Metrology Conference last month.

We are pleased to propose a collaboration framework for the calibration and characterization of your temperature sensor product line. Benou operates an ISO 17025 accredited calibration laboratory with measurement capabilities from -80°C to +500°C and uncertainties as low as ±0.01°C.

Our proposed scope of services includes:

- Initial calibration of production units against traceable standards
- Periodic re-calibration on an annual cycle
- Uncertainty budget analysis for your specific measurement configurations
- Technical consultation on measurement system design

We would be happy to arrange a visit to our laboratory at your convenience to discuss the technical details and demonstrate our capabilities.

Please find enclosed our complete service catalog along with our accreditation certificate for your review.

We look forward to the opportunity of working together.
