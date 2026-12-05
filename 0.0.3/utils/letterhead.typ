// Shared letterhead block: logo left, sender details right, line below
#import "theme.typ": ink, rule


#let letterhead(
  logo: none,
  sender-name: none,
  sender-address: none,
  sender-phone: none,
  sender-email: none,
  sender-url: none,
) = {
  grid(
    columns: (1fr, auto),
    align: (left + bottom, right + bottom),
    { if logo != none { image(logo, height: 2em) } },
    {
      set text(size: 8pt, fill: ink.body)
      if sender-name != none { text(weight: "bold", sender-name); linebreak() }
      if sender-address != none { sender-address; linebreak() }
      if sender-phone != none { [Tel: #sender-phone]; linebreak() }
      if sender-email != none { sender-email; linebreak() }
      if sender-url != none { sender-url }
    },
  )
  v(0.3em)
  line(length: 100%, stroke: rule.base)
}
