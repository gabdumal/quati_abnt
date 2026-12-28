// # Bibliography Citation Author Rules. Regras de autoria nas citações.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let (apply_bibliography, cite_prose) = quati-abnt.bibliography.configure()
#show: apply_bibliography

#set page(paper: "a4", margin: 2cm)
#set text(font: "Liberation Serif", size: 12pt)

= Citation abbreviation and complete reference names

Three-author parenthetical citation (all names): @three_authors_2023.

Three-author prose citation (all names): #cite_prose(<three_authors_2023>).

Four-author parenthetical citation (first author plus et al.): @four_authors_2023.

Four-author prose citation (first author plus et al.): #cite_prose(<four_authors_2023>).

= Same surname and publication year

Both works have four authors and begin with Silva. The intended ABNT output uses given-name initials to disambiguate the
citations, while the reference list retains all four authors. Typst 0.15.1 /
Hayagriva 0.10.1 has a known issue that may truncate the reference author list
in this exact situation; see `docs/modules/bibliography.md`.

Parenthetical citation by Alice: @silva_alice_2023.

Parenthetical citation by Bruno: @silva_bruno_2023.

Prose citation by Alice: #cite_prose(<silva_alice_2023>).

Prose citation by Bruno: #cite_prose(<silva_bruno_2023>).

= Same author and publication year

Different works by the same author published in 2023 must receive lettered
year suffixes in citations and references.

Parenthetical citation of the first work: @ramos_2023_first.

Parenthetical citation of the second work: @ramos_2023_second.

Prose citation of the first work: #cite_prose(<ramos_2023_first>).

Prose citation of the second work: #cite_prose(<ramos_2023_second>).

#bibliography("../../fixtures/bibliography/citation_author_rules.bib")
