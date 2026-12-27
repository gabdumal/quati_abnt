// An intentionally profile-free, slide-like document. This tests that the
// public features can be composed without article or academic_work templates.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

#set page(
  width: 16cm,
  height: 9cm,
  margin: 0.8cm,
)
#set text(
  font: "Liberation Sans",
  size: 18pt,
)

#show: it => quati-abnt.link.template(it)
#show: it => quati-abnt.bibliography.template(it, element_title: "Sources")
#show: it => quati-abnt.note.template(it, should_display_notes: true)
#show: it => quati-abnt.footnote.template(it)

= Reusable features in a custom layout

A custom document can cite a source without adopting either ABNT document
profile. This example cites @typst_manual and adds a footnote.#footnote[This
footnote is provided by the independent footnote feature.]

#quati-abnt.note.todo_note[Review the source attribution before presenting this slide.]

#bibliography("references.bib")
