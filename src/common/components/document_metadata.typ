// # Document metadata. Metadados do documento.
// Shared language and complete document-metadata contracts for both profiles.

#import "validation.typ": (
  fail_validation, require_array, require_content, require_dictionary, require_dictionary_fields, require_one_of,
  require_string,
)

#let subtag_matches_pattern(subtag, pattern) = {
  let pattern_match_of_subtag = subtag.match(regex(pattern))
  pattern_match_of_subtag != none and pattern_match_of_subtag.start == 0 and pattern_match_of_subtag.end == subtag.len()
}

// Accept the Typst-compatible language[-Script][-REGION] subset. Typst's text element receives these components separately as `lang`, `script`, and `region`; region is limited to ISO 3166-1 alpha-2 codes. Numeric regions, extensions, variants, and private-use subtags are intentionally rejected.
#let metadata_for_language_tag(language_tag) = {
  require_string(language_tag, "language_tag")

  let subtags_of_language_tag = language_tag.split("-")
  if subtags_of_language_tag.len() < 1 or subtags_of_language_tag.len() > 3 {
    fail_validation(
      "language_tag",
      "unsupported tag `"
        + language_tag
        + "`. Use language[-Script][-REGION] with a two-letter region, such as \"pt-BR\" or \"zh-Hant-TW\".",
    )
  }

  let subtag_of_language = subtags_of_language_tag.at(0)
  if not subtag_matches_pattern(subtag_of_language, "[A-Za-z]{2,3}") {
    fail_validation(
      "language_tag",
      "invalid language subtag in `" + language_tag + "`. Use a two- or three-letter ISO 639 language code.",
    )
  }

  let script = auto
  let region = none

  if subtags_of_language_tag.len() == 2 {
    let subtag_after_language = subtags_of_language_tag.at(1)
    if subtag_matches_pattern(subtag_after_language, "[A-Za-z]{4}") {
      script = lower(subtag_after_language)
    } else if subtag_matches_pattern(subtag_after_language, "[A-Za-z]{2}") {
      region = upper(subtag_after_language)
    } else {
      fail_validation(
        "language_tag",
        "invalid script or region subtag in `" + language_tag + "`. A region must contain two letters.",
      )
    }
  } else if subtags_of_language_tag.len() == 3 {
    let subtag_of_script = subtags_of_language_tag.at(1)
    let subtag_of_region = subtags_of_language_tag.at(2)
    if not subtag_matches_pattern(subtag_of_script, "[A-Za-z]{4}") {
      fail_validation(
        "language_tag",
        "invalid script subtag in `" + language_tag + "`. A script subtag must contain four letters.",
      )
    }
    if not subtag_matches_pattern(subtag_of_region, "[A-Za-z]{2}") {
      fail_validation(
        "language_tag",
        "invalid region subtag in `" + language_tag + "`. Typst text regions must use a two-letter ISO 3166-1 code.",
      )
    }
    script = lower(subtag_of_script)
    region = upper(subtag_of_region)
  }

  let canonical_tag_of_language = lower(language_tag)

  (
    lang: lower(subtag_of_language),
    script: script,
    region: region,
    canonical: canonical_tag_of_language,
  )
}

#let apply_language_to_content(
  body,
  language_tag: none,
) = {
  require_string(language_tag, "language_tag")
  require_content(body, "body")

  let metadata_of_language_tag = metadata_for_language_tag(language_tag)
  text(
    lang: metadata_of_language_tag.lang,
    script: metadata_of_language_tag.script,
    region: metadata_of_language_tag.region,
  )[#body]
}

// Validate one language bundle. The language applies to both its title and abstract, keeping those two pieces together and preventing language drift.
#let validate_metadata_for_language(
  metadata_of_language,
  validation_path: "metadata_of_language",
) = {
  require_string(validation_path, "validation_path")
  require_dictionary_fields(
    metadata_of_language,
    validation_path,
    ("language", "document_title", "abstract"),
    allowed_fields: ("language", "document_title", "abstract"),
  )
  let metadata_of_language_tag = metadata_for_language_tag(metadata_of_language.language)

  let validation_path_of_title = validation_path + ".document_title"
  require_dictionary_fields(
    metadata_of_language.document_title,
    validation_path_of_title,
    ("text", "subtitle"),
    allowed_fields: ("text", "subtitle"),
  )
  require_content(metadata_of_language.document_title.text, validation_path_of_title + ".text")
  if metadata_of_language.document_title.subtitle != none {
    require_content(metadata_of_language.document_title.subtitle, validation_path_of_title + ".subtitle")
  }

  let metadata_of_abstract = metadata_of_language.abstract
  let validation_path_of_abstract = validation_path + ".abstract"
  require_dictionary_fields(
    metadata_of_abstract,
    validation_path_of_abstract,
    ("element_title", "body", "keywords_title", "keywords"),
    allowed_fields: ("element_title", "body", "keywords_title", "keywords"),
  )
  require_content(metadata_of_abstract.element_title, validation_path_of_abstract + ".element_title")
  require_content(metadata_of_abstract.body, validation_path_of_abstract + ".body")
  require_content(metadata_of_abstract.keywords_title, validation_path_of_abstract + ".keywords_title")
  require_array(metadata_of_abstract.keywords, validation_path_of_abstract + ".keywords", allow_empty: false)
  for keyword_index in range(metadata_of_abstract.keywords.len()) {
    require_content(
      metadata_of_abstract.keywords.at(keyword_index),
      validation_path_of_abstract + ".keywords[" + str(keyword_index) + "]",
    )
  }

  metadata_of_language_tag
}

// Validate the shared metadata contract. Article documents require an abstract in the main language. Academic works additionally require at least one foreign-language title-and-abstract bundle.
#let validate_metadata(metadata, profile: none) = {
  require_dictionary(metadata, "metadata")
  if profile != none { require_one_of(profile, "profile", ("article", "academic_work")) }
  // Profile metadata extends the shared language bundle. Keep profile-specific
  // objects strict while allowing shared helpers to inspect the full aggregate.
  let language_metadata_fields = ("main_language", "foreign_languages")
  let profile_metadata_fields = if profile == "article" {
    ("authors", "year")
  } else if profile == "academic_work" {
    (
      "authors",
      "advisors",
      "examination_committee",
      "organization",
      "institution",
      "department",
      "program",
      "type_of_work",
      "degree",
      "degree_topic",
      "area_of_concentration",
      "address",
      "year",
      "volume_number",
      "approval_date",
      "custom_nature",
    )
  } else {
    ()
  }
  let required_metadata_fields = language_metadata_fields + profile_metadata_fields
  require_dictionary_fields(
    metadata,
    "metadata",
    required_metadata_fields,
    allowed_fields: if profile == none { none } else { required_metadata_fields },
  )

  if profile == "article" or profile == "academic_work" {
    require_array(metadata.authors, "metadata.authors", allow_empty: false)
    require_content(metadata.year, "metadata.year")
  }

  let metadata_of_main_language = validate_metadata_for_language(
    metadata.main_language,
    validation_path: "metadata.main_language",
  )

  if type(metadata.foreign_languages) != array {
    fail_validation(
      "metadata.foreign_languages",
      "expected an ordered array; use `()` when there are no foreign languages.",
    )
  }

  let language_tags_already_used = (metadata_of_main_language.canonical,)
  for language_index in range(metadata.foreign_languages.len()) {
    let validation_path_of_language = "metadata.foreign_languages[" + str(language_index) + "]"
    let metadata_of_language = validate_metadata_for_language(
      metadata.foreign_languages.at(language_index),
      validation_path: validation_path_of_language,
    )
    if metadata_of_language.canonical in language_tags_already_used {
      fail_validation(
        validation_path_of_language + ".language",
        "duplicates a language already used by the main language or another foreign language: "
          + metadata.foreign_languages.at(language_index).language
          + ".",
      )
    }
    language_tags_already_used.push(metadata_of_language.canonical)
  }

  if profile == "academic_work" and metadata.foreign_languages.len() == 0 {
    fail_validation(
      "metadata.foreign_languages",
      "the academic_work profile requires at least one foreign-language title and abstract.",
    )
  }

  // This function validates metadata; it does not transform or return it. Keeping validators assertion-only prevents the dictionary from leaking into a surrounding content block's implicit join.
  none
}

#let abstract_for_language(metadata, language_tag: none) = {
  validate_metadata(metadata)
  require_string(language_tag, "language_tag")
  let canonical_tag_of_requested_language = metadata_for_language_tag(language_tag).canonical
  let metadata_entries_of_languages = (metadata.main_language,) + metadata.foreign_languages
  let language_entries_matching_tag = metadata_entries_of_languages.filter(
    metadata_of_language => (
      metadata_for_language_tag(metadata_of_language.language).canonical == canonical_tag_of_requested_language
    ),
  )
  if language_entries_matching_tag.len() != 1 {
    fail_validation(
      "language_tag",
      "expected exactly one document metadata entry for language `"
        + language_tag
        + "`, but found "
        + str(language_entries_matching_tag.len())
        + ".",
    )
  }
  language_entries_matching_tag.first().abstract
}
