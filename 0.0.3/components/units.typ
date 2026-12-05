// SI unit formatting: quantities, units, and number formatting

#let _superscripts = (
  "0": "\u{2070}", "1": "\u{00B9}", "2": "\u{00B2}", "3": "\u{00B3}",
  "4": "\u{2074}", "5": "\u{2075}", "6": "\u{2076}", "7": "\u{2077}",
  "8": "\u{2078}", "9": "\u{2079}", "-": "\u{207B}", "+": "\u{207A}",
)

#let _si-units = (
  "m": "m", "kg": "kg", "g": "g", "s": "s", "A": "A", "K": "K",
  "mol": "mol", "cd": "cd", "Hz": "Hz", "N": "N", "Pa": "Pa",
  "J": "J", "W": "W", "C": "C", "V": "V", "F": "F",
  "S": "S", "Wb": "Wb", "T": "T", "H": "H",
  "lm": "lm", "lx": "lx", "Bq": "Bq", "Gy": "Gy", "Sv": "Sv",
  "L": "L", "rad": "rad", "sr": "sr", "dB": "dB", "eV": "eV",
  "min": "min", "h": "h", "d": "d",
  "bar": "bar", "atm": "atm", "rpm": "rpm",
)

#let _si-unit-symbols = (
  "Ohm": "\u{03A9}", "ohm": "\u{03A9}", "deg": "\u{00B0}", "degC": "\u{00B0}C",
)

#let _si-prefixes = (
  "T": "T", "G": "G", "M": "M", "k": "k", "h": "h",
  "da": "da", "d": "d", "c": "c", "m": "m",
  "n": "n", "p": "p", "f": "f", "a": "a",
)
#let _si-prefix-mu = "mu"

#let _format-exponent(exp-str) = {
  let result = ""
  for ch in exp-str {
    let sup = _superscripts.at(ch, default: none)
    if sup != none { result += sup } else { result += ch }
  }
  result
}

#let _parse-unit-token(token) = {
  let base = token
  let exp = none

  let caret = token.position("^")
  if caret != none {
    base = token.slice(0, caret)
    let rest = token.slice(caret + 1)
    if rest.starts-with("{") and rest.ends-with("}") {
      exp = rest.slice(1, rest.len() - 1)
    } else {
      exp = rest
    }
  }

  if base in _si-unit-symbols {
    let rendered = _si-unit-symbols.at(base)
    if exp != none { rendered = [#rendered#_format-exponent(exp)] }
    return rendered
  }

  if base in _si-units {
    let rendered = text(style: "normal", _si-units.at(base))
    if exp != none { rendered = [#rendered#_format-exponent(exp)] }
    return rendered
  }

  if base.starts-with(_si-prefix-mu) and base.len() > 2 {
    let remainder = base.slice(2)
    if remainder in _si-units {
      let rendered = text(style: "normal", [#sym.mu#_si-units.at(remainder)])
      if exp != none { rendered = [#rendered#_format-exponent(exp)] }
      return rendered
    }
  }

  // "u" as micro shorthand: um, us, uA, uF, … → µm, µs, µA, µF. Tried before
  // the prefix table so it cannot be read as some other prefix plus a unit.
  if base.starts-with("u") and base.len() > 1 {
    let remainder = base.slice(1)
    if remainder in _si-units or remainder in _si-unit-symbols {
      let unit-text = if remainder in _si-unit-symbols { _si-unit-symbols.at(remainder) } else { _si-units.at(remainder) }
      let rendered = text(style: "normal", [#sym.mu#unit-text])
      if exp != none { rendered = [#rendered#_format-exponent(exp)] }
      return rendered
    }
  }

  // Order matters: "da" must be tried before "d", or "dam" would be read as
  // deci-"am". Whole-unit lookups above run first for the same reason — "min",
  // "mol", "cd" and "h" are units, not a prefix plus something.
  for prefix-key in ("da", "T", "G", "M", "k", "h", "d", "c", "m", "n", "p", "f", "a") {
    if base.starts-with(prefix-key) and base.len() > prefix-key.len() {
      let remainder = base.slice(prefix-key.len())
      if remainder in _si-units or remainder in _si-unit-symbols {
        let unit-text = if remainder in _si-unit-symbols { _si-unit-symbols.at(remainder) } else { _si-units.at(remainder) }
        let rendered = text(style: "normal", [#_si-prefixes.at(prefix-key)#unit-text])
        if exp != none { rendered = [#rendered#_format-exponent(exp)] }
        return rendered
      }
    }
  }

  let rendered = text(style: "normal", base)
  if exp != none { rendered = [#rendered#_format-exponent(exp)] }
  rendered
}

// Digit grouping, shared with the invoice layout's money formatter — which is
// why the separator is a parameter: SI groups with a thin space, Swiss money
// with an apostrophe (12'500.00).
#let group-digits(s, from-right: true, sep: "\u{2009}") = {
  if s.len() <= 3 { return s }
  let chars = s.clusters()
  let groups = ()
  if from-right {
    let i = chars.len()
    while i > 0 {
      let start = calc.max(0, i - 3)
      groups.push(chars.slice(start, i).join())
      i = start
    }
    groups = groups.rev()
  } else {
    let i = 0
    while i < chars.len() {
      let end = calc.min(chars.len(), i + 3)
      groups.push(chars.slice(i, end).join())
      i = end
    }
  }
  groups.join(sep)
}

// Digits grouped in threes either side of the decimal separator (SI style).
//
// A number is rendered through `repr`, which has two habits worth knowing:
// outside a middle band of magnitudes it switches to "1.5e-7", and it marks a
// whole float with a trailing ".0". Both are handled below — grouping the raw
// repr used to print "1 e-7" and "10 000 000 000.0". Pass a string to bypass
// repr entirely and control the digits exactly: num("1500.0") keeps its zero.
#let num(n, decimal: ".") = {
  let from-repr = type(n) != str
  let s = if from-repr { repr(n) } else { n }
  let negative = s.starts-with("-")
  if negative { s = s.slice(1) }

  // Split an exponent off before grouping, and typeset it as a ×10ⁿ factor.
  let exponent = none
  let e = s.position("e")
  if e != none {
    exponent = s.slice(e + 1).trim("+", at: start)
    s = s.slice(0, e)
  }

  // ".0" from repr is a float type marker, not a significant digit. A string
  // the caller wrote is left exactly as written — that is the escape hatch.
  if from-repr and s.ends-with(".0") { s = s.slice(0, -2) }

  let parts = s.split(".")
  let int-part = group-digits(parts.at(0), from-right: true)
  let result = if negative { [−#int-part] } else { int-part }

  if parts.len() > 1 {
    let frac-part = group-digits(parts.at(1), from-right: false)
    result = [#result#decimal#frac-part]
  }
  if exponent != none {
    result = [#result#h(0.2em)#sym.times#h(0.2em)10#_format-exponent(exponent)]
  }
  result
}

#let unit(u, per: "power") = {
  let tokens = u.split(regex("\s+")).filter(t => t != "")
  if per == "slash" {
    let numerator = ()
    let denominator = ()
    for token in tokens {
      let caret = token.position("^")
      if caret != none {
        let exp-part = token.slice(caret + 1)
        let exp-str = if exp-part.starts-with("{") and exp-part.ends-with("}") { exp-part.slice(1, exp-part.len() - 1) } else { exp-part }
        if exp-str.starts-with("-") {
          let pos-exp = exp-str.slice(1)
          let new-token = token.slice(0, caret)
          if pos-exp != "1" { new-token = new-token + "^{" + pos-exp + "}" }
          denominator.push(_parse-unit-token(new-token))
        } else {
          numerator.push(_parse-unit-token(token))
        }
      } else {
        numerator.push(_parse-unit-token(token))
      }
    }
    let num-part = if numerator.len() == 0 { [1] } else { numerator.join(sym.dot.c) }
    if denominator.len() == 0 { return num-part }
    let den-part = if denominator.len() == 1 { denominator.first() } else { [(#denominator.join(sym.dot.c))] }
    [#num-part\/#den-part]
  } else {
    tokens.map(t => _parse-unit-token(t)).join(sym.dot.c)
  }
}

#let qty(value, u, decimal: ".", per: "power") = {
  [#num(value, decimal: decimal)#h(0.2em)#unit(u, per: per)]
}
