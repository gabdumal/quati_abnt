// # People. Pessoas.

#import "../../common/components/validation.typ": (
  require_array, require_content, require_dictionary_fields, require_font_family, require_optional_one_of,
  require_positive_integer,
)

// NBR 6022:2018 §5.1.2 recommends author-specific notes with a call system distinct from citation calls.
#let author_curriculum_footnote(body, author_number) = {
  require_content(body, "body")
  require_positive_integer(author_number, "author_number")
  footnote(
    numbering: _ => numbering("*", author_number),
    body,
  )
}

#let print_person(
  person,
  author_number: 1,
  font_family_of_highlighted_text: none,
) = context {
  require_dictionary_fields(
    person,
    "person",
    ("first_name", "last_name", "curriculum"),
    allowed_fields: ("first_name", "middle_name", "last_name", "curriculum", "gender"),
  )
  require_content(person.first_name, "person.first_name")
  require_content(person.last_name, "person.last_name")
  require_content(person.curriculum, "person.curriculum")
  require_positive_integer(author_number, "author_number")
  require_font_family(font_family_of_highlighted_text, "font_family_of_highlighted_text")

  let middle_name_of_person = person.at("middle_name", default: none)
  if middle_name_of_person != none { require_content(middle_name_of_person, "person.middle_name") }
  if "gender" in person { require_optional_one_of(person.gender, "person.gender", ("m", "f")) }

  [#person.first_name#if middle_name_of_person != none [
      #middle_name_of_person] #person.last_name#author_curriculum_footnote(person.curriculum, author_number)]
}

#let print_people(
  people,
  separator: ", ",
  font_family_of_highlighted_text: none,
) = {
  require_array(people, "people", allow_empty: false)
  require_content(separator, "separator")
  require_font_family(font_family_of_highlighted_text, "font_family_of_highlighted_text")

  range(people.len())
    .map(
      author_index => print_person(
        people.at(author_index),
        author_number: author_index + 1,
        font_family_of_highlighted_text: font_family_of_highlighted_text,
      ),
    )
    .join(separator)
}
