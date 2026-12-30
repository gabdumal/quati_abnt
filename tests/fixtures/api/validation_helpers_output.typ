// # Validation Helpers Output. Saída dos Auxiliares de Validação.

#import "@preview/quati-abnt:0.3.0" as quati-abnt
#import "../../../src/common/components/validation.typ": (
  require_content, require_dictionary_fields, require_label, require_one_of, require_string,
)
#import "../../../template/academic_work/data/terms.typ": term_for_key

// Successful validation calls should not contribute visible content to the document.
#require_string("en-US", "language_tag")
#require_label(<citation-key>, "key")
#require_content([A validated content block.], "body")
#require_content("", "empty_body") // Empty content is still a correctly typed value.
#require_dictionary_fields((name: "Typst"), "entry", ("name",))
#require_one_of("m", "gender", ("m", "f"))

#let parsed = quati-abnt.common.components.metadata_for_language_tag(language_tag: "zh-Hant-TW")

VALIDATION_HELPERS_OUTPUT
Parsed language tag: #(parsed.lang)-#(parsed.script)-#(parsed.region) (#parsed.canonical).
Glossary term: #term_for_key("link").
