// # Document metadata. Metadados do documento.
// Shared metadata contract for the article and academic-work profiles.

#import "validation.typ": (
  fail_argument, require_content, require_dictionary, require_dictionary_fields, require_one_of,
  require_string,
)

#let matches_entire(value, pattern) = {
  let result = value.match(regex(pattern))
  result != none and result.start == 0 and result.end == value.len()
}

// Accept the Typst-compatible language[-Script][-REGION] subset. Typst's
// text element receives these components separately as `lang`, `script`, and
// `region`; region is limited to ISO 3166-1 alpha-2 codes. Numeric regions,
// extensions, variants, and private-use subtags are intentionally rejected.
#let parse_language_tag(language_tag: none) = {
  require_string(language_tag, "language_tag")

  let parts = language_tag.split("-")
  if parts.len() < 1 or parts.len() > 3 {
    fail_argument(
      "language_tag",
      "unsupported tag `"
        + language_tag
        + "`. Use language[-Script][-REGION] with a two-letter region, such as \"pt-BR\" or \"zh-Hant-TW\".",
    )
  }

  let language = parts.at(0)
  if not matches_entire(language, "[A-Za-z]{2,3}") {
    fail_argument(
      "language_tag",
      "invalid language subtag in `" + language_tag + "`. Use a two- or three-letter ISO 639 language code.",
    )
  }

  let script = auto
  let region = none

  if parts.len() == 2 {
    let subtag = parts.at(1)
    if matches_entire(subtag, "[A-Za-z]{4}") {
      script = lower(subtag)
    } else if matches_entire(subtag, "[A-Za-z]{2}") {
      region = upper(subtag)
    } else {
      fail_argument(
        "language_tag",
        "invalid script or region subtag in `" + language_tag + "`. A region must contain two letters.",
      )
    }
  } else if parts.len() == 3 {
    let script_subtag = parts.at(1)
    let region_subtag = parts.at(2)
    if not matches_entire(script_subtag, "[A-Za-z]{4}") {
      fail_argument(
        "language_tag",
        "invalid script subtag in `" + language_tag + "`. A script subtag must contain four letters.",
      )
    }
    if not matches_entire(region_subtag, "[A-Za-z]{2}") {
      fail_argument(
        "language_tag",
        "invalid region subtag in `" + language_tag + "`. Typst text regions must use a two-letter ISO 3166-1 code.",
      )
    }
    script = lower(script_subtag)
    region = upper(region_subtag)
  }

  let canonical = lower(language)
  let canonical = if script == auto { canonical } else { canonical + "-" + script }
  let canonical = if region == none { canonical } else { canonical + "-" + region }

  (
    lang: lower(language),
    script: script,
    region: region,
    canonical: canonical,
  )
}

#let with_language(language_tag: none, body: none) = {
  require_string(language_tag, "language_tag")
  require_content(body, "body")

  let language = parse_language_tag(language_tag: language_tag)
  text(
    lang: language.lang,
    script: language.script,
    region: language.region,
  )[#body]
}

#let require_fields(value, fields, description, allowed_fields: none) = {
  require_dictionary_fields(
    value,
    description,
    fields,
    allowed_fields: allowed_fields,
  )
}

// Validate one language bundle. The language applies to both its title and
// abstract, keeping those two pieces together and preventing language drift.
#let validate_language_entry(language_entry, description) = {
  require_dictionary_fields(
    language_entry,
    description,
    ("language", "document_title", "abstract"),
    allowed_fields: ("language", "document_title", "abstract"),
  )
  let language = parse_language_tag(language_tag: language_entry.language)

  let title_description = description + ".document_title"
  require_dictionary_fields(
    language_entry.document_title,
    title_description,
    ("text", "subtitle"),
    allowed_fields: ("text", "subtitle"),
  )
  require_content(language_entry.document_title.text, title_description + ".text")
  if language_entry.document_title.subtitle != none {
    require_content(language_entry.document_title.subtitle, title_description + ".subtitle")
  }

  let abstract = language_entry.abstract
  let abstract_description = description + ".abstract"
  require_dictionary_fields(
    abstract,
    abstract_description,
    ("element_title", "body", "keywords_title", "keywords"),
    allowed_fields: ("element_title", "body", "keywords_title", "keywords"),
  )
  require_content(abstract.element_title, abstract_description + ".element_title")
  require_content(abstract.body, abstract_description + ".body")
  require_content(abstract.keywords_title, abstract_description + ".keywords_title")
  if type(abstract.keywords) != array or abstract.keywords.len() == 0 {
    fail_argument(abstract_description + ".keywords", "expected a non-empty ordered array.")
  }
  for keyword_index in range(abstract.keywords.len()) {
    require_content(
      abstract.keywords.at(keyword_index),
      abstract_description + ".keywords[" + str(keyword_index) + "]",
    )
  }

  language
}

// Validate the shared metadata contract. Article documents require an abstract
// in the main language. Academic works additionally require at least one
// foreign-language title-and-abstract bundle.
#let validate_document_metadata(document_metadata: none, profile: none) = {
  require_dictionary(document_metadata, "document_metadata")
  if profile != none { require_one_of(profile, "profile", ("article", "academic_work")) }
  require_fields(
    document_metadata,
    ("main_language", "foreign_languages"),
    "document_metadata",
    allowed_fields: ("main_language", "foreign_languages"),
  )

  let main_language = validate_language_entry(
    document_metadata.main_language,
    "document_metadata.main_language",
  )

  if type(document_metadata.foreign_languages) != array {
    fail_argument(
      "document_metadata.foreign_languages",
      "expected an ordered array; use `()` when there are no foreign languages.",
    )
  }

  let used_languages = (main_language.canonical,)
  for index in range(document_metadata.foreign_languages.len()) {
    let description = "document_metadata.foreign_languages[" + str(index) + "]"
    let language = validate_language_entry(document_metadata.foreign_languages.at(index), description)
    if language.canonical in used_languages {
      fail_argument(
        description + ".language",
        "duplicates a language already used by the main language or another foreign language: "
          + document_metadata.foreign_languages.at(index).language
          + ".",
      )
    }
    used_languages.push(language.canonical)
  }

  if profile == "academic_work" and document_metadata.foreign_languages.len() == 0 {
    fail_argument(
      "document_metadata.foreign_languages",
      "the academic_work profile requires at least one foreign-language title and abstract.",
    )
  }

  // This function validates metadata; it does not transform or return it.
  // Keeping validators assertion-only prevents the dictionary from leaking
  // into a surrounding content block's implicit join.
  none
}

#let get_abstract_for_language(document_metadata: none, language_tag: none) = {
  validate_document_metadata(document_metadata: document_metadata)
  require_string(language_tag, "language_tag")
  let requested = parse_language_tag(language_tag: language_tag).canonical
  let language_entries = (document_metadata.main_language,) + document_metadata.foreign_languages
  let matches = language_entries.filter(
    language_entry => parse_language_tag(language_tag: language_entry.language).canonical == requested,
  )
  if matches.len() != 1 {
    fail_argument(
      "language_tag",
      "expected exactly one metadata entry for language `" + language_tag + "`, but found " + str(matches.len()) + ".",
    )
  }
  matches.first().abstract
}
