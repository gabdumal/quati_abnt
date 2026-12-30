// # Supplementary material in slides. Material suplementar em slides.

#import "@preview/quati-abnt:0.3.0" as quati-abnt

#set page(paper: "presentation-16-9", margin: 0.8in)
#set text(
  font: "Liberation Sans",
  size: 24pt,
  lang: "pt",
  region: "BR",
)
#set heading(numbering: none)
#show heading.where(level: 1): set text(weight: "bold")

= Main slide

This 24 pt slide keeps Typst's native line-box and paragraph-spacing defaults.

#quati-abnt.supplementary_material.include_appendix(
  title: [Presentation handout],
  lettered: false,
)[This is a single unlettered appendix, as permitted by NBR 6029:2023 §4.2.3.4.]

#quati-abnt.supplementary_material.include_annex(
  title: [Reference document],
  lettered: false,
)[This is a single unlettered annex, as permitted by NBR 6029:2023 §4.2.3.5.]
