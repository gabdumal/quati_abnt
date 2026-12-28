// # 24 pt Slides. Apresentação em 24 pt.
// This is a standalone presentation-style document: no ABNT profile/template.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

// Reverse the module order here to check that the two transformations compose.
#show: quati-abnt.footnotes.configure()
#show: quati-abnt.links.configure()

#set page(paper: "presentation-16-9", margin: 0.8in)
#set text(font: "Liberation Sans", size: 24pt)
#set par(leading: 1.2em, spacing: 0.8em)

#align(center)[
  #text(size: 1.4em, weight: "bold")[Typography in a slide deck]
]

This presentation sets its global text size to 24 pt.
The footnote should
therefore be approximately 22 pt, using the module's 0.916667em factor.
#footnote[FOOTNOTE_SIZE_CHECK_24PT: This note must render at 22 pt, scaling from the 24 pt presentation flow rather than a hardcoded ABNT 12 pt baseline.
  It also contains a #link("https://typst.app/")[hyperlink] to exercise the links module.]

#pagebreak()

#align(center)[
  #text(size: 1.4em, weight: "bold")[A second slide]
]

The second slide remains in the same global 24 pt presentation style.
#footnote[FOOTNOTE_SIZE_CHECK_24PT_SECOND: This second footnote should also render at 22 pt and retain its linked marker.]
