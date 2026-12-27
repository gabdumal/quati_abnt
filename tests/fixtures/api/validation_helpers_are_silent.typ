// Validation helpers assert constraints but must never contribute values to
// Typst's implicit block join. This keeps language-tag dictionaries and content
// returned by public components intact.
#import "@preview/quati-abnt:0.3.0" as quati-abnt
#import "../../../src/common/components/validation.typ": (
  require_content, require_dictionary_fields, require_label, require_one_of, require_string,
)
#import "../../../template/academic_work/data/terms.typ": get_term

#assert(require_string("en-US", "language_tag") == none)
#assert(require_label(<citation-key>, "key") == none)
#assert(require_content([A validated content block.], "body") == none)
#assert(require_dictionary_fields((name: "Typst"), "entry", ("name",)) == none)
#assert(require_one_of("m", "gender", ("m", "f")) == none)

#let parsed = quati-abnt.common.components.parse_language_tag(language_tag: "zh-Hant-TW")
#assert(parsed.lang == "zh")
#assert(parsed.script == "hant")
#assert(parsed.region == "TW")
#assert(parsed.canonical == "zh-hant-tw")

// This imports the same terms module that raised the user's diagnostic and
// ensures `get_term` still returns the validated foreign-language content.
#let link_term = get_term("link")
#assert(type(link_term) == content)
#link_term
