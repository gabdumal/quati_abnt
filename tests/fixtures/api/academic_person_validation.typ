// Regression coverage for optional middle names and richer advisor/examiner records.
#import "../../../src/academic_work/components/advisors.typ": print_advisors
#import "../../../src/academic_work/components/examiner.typ": print_examiner
#import "../../../src/academic_work/components/nature.typ": print_nature
#import "../../../src/academic_work/components/people.typ": print_person
#import "../../../src/academic_work/components/institutional_information.typ": print_institutional_information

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

#print_advisors(advisors: (advisor,))
#print_examiner(examiner: advisor)

#print_nature(
  authors: ((
    first_name: [Ana],
    middle_name: none,
    last_name: [Silva],
    gender: "f",
  ),),
  organization: (name: [Universidade de Exemplo], gender: "f"),
  program: (name: [Programa de Pós-Graduação], gender: "m"),
  type_of_work: (name: [dissertação], gender: "f"),
  degree: (title: (masculine: [mestre], feminine: [mestra])),
  degree_topic: [Ciência da Computação],
)

// Optional gender values supplied as `none` behave like omitted fields.
#print_person(person: (first_name: [João], middle_name: none, last_name: [Santos], gender: none))
#print_institutional_information(organization: (name: [Universidade de Exemplo], gender: none))
