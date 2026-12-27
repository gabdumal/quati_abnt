// # Abstract. Resumo.
// NBR 14724:2024 4.2.1.7, NBR 14724:2024 4.2.1.8.

#import "../style.typ": leading_for_common_text
#import "document_metadata.typ": parse_language_tag, with_language
#import "foreign_text.typ": foreign_text
#import "validation.typ": require_array, require_content, require_dictionary_fields, require_string

// Render a language-specific abstract. Its body and keyword line are
// automatically tagged and emphasized when their language differs from the
// document's main language. Callers must not wrap these passages manually.
#let include_abstract(abstract: none, main_language: none) = {
  require_dictionary_fields(
    abstract,
    "abstract",
    ("language", "element_title", "body", "keywords_title", "keywords"),
    allowed_fields: ("language", "element_title", "body", "keywords_title", "keywords"),
  )
  require_string(main_language, "main_language")
  require_content(abstract.element_title, "abstract.element_title")
  require_content(abstract.body, "abstract.body")
  require_content(abstract.keywords_title, "abstract.keywords_title")
  require_array(abstract.keywords, "abstract.keywords", allow_empty: false)
  for index in range(abstract.keywords.len()) {
    require_content(abstract.keywords.at(index), "abstract.keywords[" + str(index) + "]")
  }

  let abstract_language = parse_language_tag(language_tag: abstract.language)
  let document_language = parse_language_tag(language_tag: main_language)
  let is_foreign = abstract_language.canonical != document_language.canonical

  with_language(
    language_tag: abstract.language,
    body: [
      #heading(
        numbering: none,
        outlined: false,
      )[
        #abstract.element_title
      ]

      #align(left)[
        #let abstract_content = [
          #abstract.body
          #v(leading_for_common_text)

          #par(first-line-indent: 0cm)[
            #text(weight: "bold")[#abstract.keywords_title:]
            #abstract.keywords.join(";").
          ]
        ]
        #if is_foreign {
          foreign_text(language_tag: abstract.language)[#abstract_content]
        } else {
          abstract_content
        }
      ]
    ],
  )
}
