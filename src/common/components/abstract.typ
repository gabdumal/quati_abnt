// # Abstract. Resumo.
// NBR 14724:2024 4.2.1.7, NBR 14724:2024 4.2.1.8.

#import "../style.typ": leading_for_common_text
#import "document_metadata.typ": with_language

// Render one language-specific abstract entry from document_metadata.abstracts.
#let include_abstract(abstract) = with_language(
  abstract.language,
  [
    #heading(
      numbering: none,
      outlined: false,
    )[
      #abstract.element_title
    ]

    #align(left)[
      #abstract.body
      #v(leading_for_common_text)

      // NBR 6028:2021: keywords are introduced by a label, separated by
      // semicolons, and terminated with a period.
      #par(first-line-indent: 0cm)[
        #text(weight: "bold")[#abstract.keywords_title:]
        #abstract.keywords.join(";").
      ]
    ]
  ],
)
