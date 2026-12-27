// # Document metadata. Metadados do documento.
// Shared metadata contract for the article and academic-work profiles.

#let matches_entire(value, pattern) = {
  let result = value.match(regex(pattern))
  result != none and result.start == 0 and result.end == value.len()
}

// Accept the Typst-compatible language[-Script][-REGION] subset. Typst's
// text element receives these components separately as `lang`, `script`, and
// `region`; region is limited to ISO 3166-1 alpha-2 codes. Numeric regions,
// extensions, variants, and private-use subtags are intentionally rejected.
#let parse_language_tag(language_tag) = {
  if type(language_tag) != str {
    panic("A document metadata language tag must be a string, such as \"pt-BR\" or \"en-US\".")
  }

  let parts = language_tag.split("-")
  if parts.len() < 1 or parts.len() > 3 {
    panic("Unsupported language tag `" + language_tag + "`. Use language[-Script][-REGION] with a two-letter region, such as \"pt-BR\" or \"zh-Hant-TW\".")
  }

  let language = parts.at(0)
  if not matches_entire(language, "[A-Za-z]{2,3}") {
    panic("Invalid language subtag in `" + language_tag + "`. Use a two- or three-letter ISO 639 language code.")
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
      panic("Invalid script or region subtag in `" + language_tag + "`. A region must contain two letters.")
    }
  } else if parts.len() == 3 {
    let script_subtag = parts.at(1)
    let region_subtag = parts.at(2)
    if not matches_entire(script_subtag, "[A-Za-z]{4}") {
      panic("Invalid script subtag in `" + language_tag + "`. A script subtag must contain four letters.")
    }
    if not matches_entire(region_subtag, "[A-Za-z]{2}") {
      panic("Invalid region subtag in `" + language_tag + "`. Typst text regions must use a two-letter ISO 3166-1 code.")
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

#let with_language(language_tag, body) = {
  let language = parse_language_tag(language_tag)
  text(
    lang: language.lang,
    script: language.script,
    region: language.region,
  )[#body]
}

#let has_nonempty_content(value) = {
  if value == none {
    false
  } else if type(value) == str {
    value.trim() != ""
  } else if type(value) == content {
    if value.has("children") {
      value.children.any(child => has_nonempty_content(child))
    } else if value.has("text") {
      value.text.trim() != ""
    } else if value.has("body") {
      has_nonempty_content(value.body)
    } else {
      true
    }
  } else {
    false
  }
}

#let require_fields(value, fields, description) = {
  if type(value) != dictionary {
    panic(description + " must be a dictionary.")
  }
  for field in fields {
    if not value.has(field) {
      panic(description + " is missing the required `" + field + "` field.")
    }
  }
}

// Validate the shared metadata contract. Article documents require an abstract
// in the main language. Academic works additionally require at least one
// abstract in a different language.
#let validate_document_metadata(document_metadata, profile) = {
  if profile != "article" and profile != "academic_work" {
    panic("The document metadata validator supports only the `article` and `academic_work` profiles.")
  }

  require_fields(
    document_metadata,
    ("main_title", "translated_titles", "abstracts"),
    "document_metadata",
  )

  let main_title = document_metadata.main_title
  require_fields(main_title, ("language", "text", "subtitle"), "document_metadata.main_title")
  let main_language = parse_language_tag(main_title.language)
  if not has_nonempty_content(main_title.text) {
    panic("document_metadata.main_title.text must not be empty.")
  }
  if main_title.subtitle != none and not has_nonempty_content(main_title.subtitle) {
    panic("document_metadata.main_title.subtitle must be none or non-empty content.")
  }

  if type(document_metadata.translated_titles) != array {
    panic("document_metadata.translated_titles must be an ordered array. Use () when there are no translated titles.")
  }

  let title_languages = (main_language.canonical,)
  for index in range(document_metadata.translated_titles.len()) {
    let translated_title = document_metadata.translated_titles.at(index)
    let description = "document_metadata.translated_titles[" + str(index) + "]"
    require_fields(translated_title, ("language", "text", "subtitle"), description)
    let language = parse_language_tag(translated_title.language)
    if language.canonical in title_languages {
      panic(description + " duplicates a language already used by the main title or another translated title: " + translated_title.language + ".")
    }
    if not has_nonempty_content(translated_title.text) {
      panic(description + ".text must not be empty.")
    }
    if translated_title.subtitle != none and not has_nonempty_content(translated_title.subtitle) {
      panic(description + ".subtitle must be none or non-empty content.")
    }
    title_languages.push(language.canonical)
  }

  if type(document_metadata.abstracts) != array or document_metadata.abstracts.len() == 0 {
    panic("document_metadata.abstracts must be a non-empty ordered array.")
  }

  let abstract_languages = ()
  for index in range(document_metadata.abstracts.len()) {
    let abstract = document_metadata.abstracts.at(index)
    let description = "document_metadata.abstracts[" + str(index) + "]"
    require_fields(
      abstract,
      ("language", "element_title", "body", "keywords_title", "keywords"),
      description,
    )
    let language = parse_language_tag(abstract.language)
    if language.canonical in abstract_languages {
      panic(description + " duplicates an abstract language: " + abstract.language + ". Provide at most one abstract for each language.")
    }
    if not has_nonempty_content(abstract.element_title) {
      panic(description + ".element_title must not be empty.")
    }
    if not has_nonempty_content(abstract.body) {
      panic(description + ".body must not be empty.")
    }
    if not has_nonempty_content(abstract.keywords_title) {
      panic(description + ".keywords_title must not be empty.")
    }
    if type(abstract.keywords) != array or abstract.keywords.len() == 0 {
      panic(description + ".keywords must be a non-empty ordered array.")
    }
    for keyword in abstract.keywords {
      if not has_nonempty_content(keyword) {
        panic(description + " contains an empty keyword.")
      }
    }
    abstract_languages.push(language.canonical)
  }

  if main_language.canonical not in abstract_languages {
    panic("The " + profile + " profile requires an abstract whose language matches document_metadata.main_title.language (" + main_title.language + ").")
  }

  if profile == "academic_work" and abstract_languages.all(language => language == main_language.canonical) {
    panic("The academic_work profile requires at least one abstract in a language different from the main title language.")
  }

  document_metadata
}

#let get_abstract_for_language(document_metadata, language_tag) = {
  let requested = parse_language_tag(language_tag).canonical
  let matches = document_metadata.abstracts.filter(
    abstract => parse_language_tag(abstract.language).canonical == requested,
  )
  if matches.len() != 1 {
    panic("Expected exactly one abstract for language `" + language_tag + "`, but found " + str(matches.len()) + ".")
  }
  matches.first()
}
