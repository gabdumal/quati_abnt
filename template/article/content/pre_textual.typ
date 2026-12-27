// # Pre-textual elements. Elementos pré-textuais.
// NBR 6022:2018 5.1

#import "../data/data.typ": authors, subtitle, title
#import "../components.typ": *
#import "../packages.typ": (
  glossarium, quati-abnt.article.components.include_abstracts, quati-abnt.article.components.include_opening,
)


// ## Title in foreign language. Título em língua estrangeira.
#let title_in_foreign_language = (
  main_title: foreign_text[Writing guide],
  subtitle: foreign_text[scientific paper],
)


// ## Abstract. Resumo.

// ### Abstract in main language. Resumo em língua principal.
#let abstract_in_main_language = {
  (
    keywords_title: "Palavras-chave",
    keywords: (
      "modelo",
      "artigo",
      "ABNT",
      "Typst",
    ),
    element_title: "Resumo",
    body: [
      Este exemplo apresenta o uso do `quati-abnt`, modelo de artigo para o Typst segundo as @nbr:pl da @abnt.
    ],
  )
}

// ### Abstract in foreign language. Resumo em língua estrangeira.
#let first_abstract_in_foreign_language = {
  (
    keywords_title: "Keywords",
    keywords: (
      "template",
      "paper",
      "ABNT",
      "Typst",
    ),
    element_title: "Abstract",
    body: [
      #text(
        lang: "en",
        region: "us",
      )[
        This example presents the use of the `quati-abnt`, a paper template for Typst according to the #glossarium.gls("nbr", plural: true, display: "Brazilian Norms (NBRs)") from the #glossarium.gls("abnt", display: "Brazilian Association of Technical Norms (ABNT)").
      ]
    ],
  )
}

// ## List of abstracts. Lista de resumos.
// Include in this list all abstracts in the order they should appear.
// Inclua nessa lista todos os resumos da ordem em que eles devem aparecer.
#let abstracts = (
  abstract_in_main_language,
  first_abstract_in_foreign_language,
)


// ## Display. Exibição.

#include_opening(
  authors: authors,
  title_in_main_language: (
    main_title: title,
    subtitle: subtitle,
  ),
  titles_in_foreign_languages: (
    title_in_foreign_language,
  ),
)

#include_abstracts(abstracts: abstracts)
