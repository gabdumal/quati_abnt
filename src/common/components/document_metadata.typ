// # Document metadata. Metadados do documento.
// Shared metadata contract for the article and academic-work profiles.

#import "validation.typ": (
  fail_argument, require_array, require_content, require_dictionary, require_dictionary_fields, require_one_of,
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

// Validate the shared metadata contract. Article documents require an abstract
// in the main language. Academic works additionally require at least one
// abstract in a different language.
#let validate_document_metadata(document_metadata: none, profile: none) = {
  require_dictionary(document_metadata, "document_metadata")
  if profile != none { require_one_of(profile, "profile", ("article", "academic_work")) }
  require_fields(
    document_metadata,
    ("main_title", "translated_titles", "abstracts"),
    "document_metadata",
    allowed_fields: ("main_title", "translated_titles", "abstracts"),
  )

  let main_title = document_metadata.main_title
  require_dictionary_fields(
    main_title,
    "document_metadata.main_title",
    ("language", "text", "subtitle"),
    allowed_fields: ("language", "text", "subtitle"),
  )

  let main_language = parse_language_tag(language_tag: main_title.language)
  require_content(main_title.text, "document_metadata.main_title.text")
  if main_title.subtitle != none { require_content(main_title.subtitle, "document_metadata.main_title.subtitle") }

  if type(document_metadata.translated_titles) != array {
    fail_argument(
      "document_metadata.translated_titles",
      "expected an ordered array; use `()` when there are no translated titles.",
    )
  }

  let title_languages = (main_language.canonical,)
  for index in range(document_metadata.translated_titles.len()) {
    let translated_title = document_metadata.translated_titles.at(index)
    let description = "document_metadata.translated_titles[" + str(index) + "]"
    require_dictionary_fields(
      translated_title,
      description,
      ("language", "text", "subtitle"),
      allowed_fields: ("language", "text", "subtitle"),
    )
    let language = parse_language_tag(language_tag: translated_title.language)
    if language.canonical in title_languages {
      fail_argument(
        description + ".language",
        "duplicates a language already used by the main title or another translated title: "
          + translated_title.language
          + ".",
      )
    }
    require_content(translated_title.text, description + ".text")
    if translated_title.subtitle != none { require_content(translated_title.subtitle, description + ".subtitle") }
    title_languages.push(language.canonical)
  }

  if type(document_metadata.abstracts) != array or document_metadata.abstracts.len() == 0 {
    fail_argument("document_metadata.abstracts", "expected a non-empty ordered array.")
  }

  let abstract_languages = ()
  for index in range(document_metadata.abstracts.len()) {
    let abstract = document_metadata.abstracts.at(index)
    let description = "document_metadata.abstracts[" + str(index) + "]"
    require_dictionary_fields(
      abstract,
      description,
      ("language", "element_title", "body", "keywords_title", "keywords"),
      allowed_fields: ("language", "element_title", "body", "keywords_title", "keywords"),
    )
    let language = parse_language_tag(language_tag: abstract.language)
    if language.canonical in abstract_languages {
      fail_argument(
        description + ".language",
        "duplicates an abstract language: " + abstract.language + ". Provide at most one abstract for each language.",
      )
    }
    require_content(abstract.element_title, description + ".element_title")
    require_content(abstract.body, description + ".body")
    require_content(abstract.keywords_title, description + ".keywords_title")
    if type(abstract.keywords) != array or abstract.keywords.len() == 0 {
      fail_argument(description + ".keywords", "expected a non-empty ordered array.")
    }
    for keyword_index in range(abstract.keywords.len()) {
      require_content(abstract.keywords.at(keyword_index), description + ".keywords[" + str(keyword_index) + "]")
    }
    abstract_languages.push(language.canonical)
  }

  if main_language.canonical not in abstract_languages {
    fail_argument(
      "document_metadata.abstracts",
      "provide an abstract whose language matches `document_metadata.main_title.language` ("
        + main_title.language
        + ").",
    )
  }

  if profile == "academic_work" and abstract_languages.all(language => language == main_language.canonical) {
    fail_argument(
      "document_metadata.abstracts",
      "the academic_work profile requires at least one abstract in a language different from the main title language.",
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
  let matches = document_metadata.abstracts.filter(
    abstract => parse_language_tag(language_tag: abstract.language).canonical == requested,
  )
  if matches.len() != 1 {
    fail_argument(
      "language_tag",
      "expected exactly one abstract for language `" + language_tag + "`, but found " + str(matches.len()) + ".",
    )
  }
  matches.first()
}
