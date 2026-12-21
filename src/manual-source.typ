// The caller reads the manual so that relative paths resolve from its directory.
// Index all regions once. Listings use the same source as the rendered examples.
#let example-listings(source, size: 9pt, leading: 0.48em, error: "Incomplete example region ") = {
  let lines = source.replace("\r\n", "\n").split("\n")
  let markers = (:)
  for (index, line) in lines.enumerate() {
    let key = line.trim()
    if key.starts-with("// region ") or key.starts-with("// endregion ") {
      if key not in markers { markers.insert(key, index) }
    }
  }

  let extract(name) = {
    let start = markers.at("// region " + name, default: none)
    let end = markers.at("// endregion " + name, default: none)
    assert(start != none and end != none and start < end, message: error + name)
    let indent = lines.at(start).position("//")
    lines.slice(start + 1, end)
      .map(line => line.slice(calc.min(indent, line.len())))
      .join("\n").trim()
  }

  let listing(name, size: size, leading: leading) = {
    let code = raw(extract(name), lang: "typ", block: true)
    if size == auto { return code }
    show raw.where(block: true): set text(size: size)
    show raw.where(block: true): set par(leading: leading)
    code
  }
  listing
}
