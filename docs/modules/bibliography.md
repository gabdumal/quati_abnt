# Bibliography module

The `bibliography` module formats author–date citations and reference lists. It
uses Typst's native bibliography element, Hayagriva, and the package's CSL
styles. Numeric citation and numeric reference-list styles are not supported.

```typst
#let (apply_bibliography, cite_prose) =
  quati-abnt.bibliography.configure(element_title: "Referências")
#show: apply_bibliography

#cite(<source_key>)
#cite_prose(<source_key>, supplement: [p. 12])
#bibliography("references.bib")
```

`element_title` is optional. `cite_prose` accepts one native Typst label as its
first argument; `supplement` and `authorless_title` are optional named
arguments. Use `authorless_title` for narrative citations of works without an
author because the pinned Hayagriva version does not supply the CSL title
substitute in that citation form.

**Known limitation:** the pinned Hayagriva version can truncate author lists in
reference entries when cited works share a first-author surname and year. The
package cannot reliably correct that processor defect through CSL alone.
