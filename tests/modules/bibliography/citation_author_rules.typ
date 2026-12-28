// # Bibliography Citation Author Rules. Regras de autoria nas citações.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let (apply_bibliography, cite_prose) = quati-abnt.bibliography.configure()
#show: apply_bibliography

#set page(paper: "a4", margin: 2cm)
#set text(font: "Liberation Serif", size: 12pt)

= All authors in citations

Parenthetical citation with four authors: @four_authors_2023.

Prose citation with four authors: #cite_prose(<four_authors_2023>).

= Same surname and publication year

Parenthetical citation by Alice: @silva_alice_2023.

Parenthetical citation by Bruno: @silva_bruno_2023.

Prose citation by Alice: #cite_prose(<silva_alice_2023>).

Prose citation by Bruno: #cite_prose(<silva_bruno_2023>).

#bibliography("../../fixtures/bibliography/citation_author_rules.bib")
