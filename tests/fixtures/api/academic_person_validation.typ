// Regression coverage for optional middle names and richer advisor/examiner records.
#import "../../../src/common/components/text.typ": capitalize_first_letter_of_content
#import "../../../src/academic_work/components/advisors.typ": print_advisors_for_academic_work
#import "../../../src/academic_work/components/examiner.typ": print_examiner_for_academic_work
#import "../../../src/academic_work/components/nature.typ": print_nature_for_academic_work
#import "../../../src/academic_work/components/people.typ": print_person_for_academic_work
#import "../../../src/academic_work/components/institutional_information.typ": print_institutional_information_for_academic_work

#let advisor = (
  first_name: [Maria],
  middle_name: none,
  last_name: [Souza],
  gender: "f",
  prefix: [Prof.ª Dr.ª],
  organization: (
    name: [Universidade de Exemplo],
    gender: none,
  ),
)

#print_advisors_for_academic_work(advisors: (advisor,))
#print_examiner_for_academic_work(examiner: advisor)

#print_nature_for_academic_work(
  authors: ((
    first_name: [Ana],
    middle_name: none,
    last_name: [Silva],
    gender: "f",
  ),),
  organization: (name: [Universidade de Exemplo], gender: "f"),
  program: (name: [Programa de Pós-Graduação], gender: "m"),
  type_of_work: (name: [dissertação _de mestrado_], gender: "f"),
  degree: (title: (masculine: [*mestre*], feminine: [*mestra*])),
  topic: [Ciência da Computação],
)

// Optional gender values supplied as `none` behave like omitted fields.
#print_person_for_academic_work(person: (first_name: [João], middle_name: none, last_name: [Santos], gender: none))
#print_institutional_information_for_academic_work(organization: (name: [Universidade de Exemplo], gender: none))

// Plain strings and rich content must capitalize their first character.
#capitalize_first_letter_of_content("quati") <capitalized-plain-string>

// Content traversal must preserve nested emphasis while capitalizing the first text node.
#capitalize_first_letter_of_content([dissertação _de mestrado_]) <capitalized-rich-text>

// Content traversal must preserve the link wrapper while capitalizing its first text node.
#capitalize_first_letter_of_content([#link("https://typst.app", [typst])]) <capitalized-link>
