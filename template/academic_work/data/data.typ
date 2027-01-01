// # Academic Work Metadata. Metadados para Trabalho Acadêmico.


// Language tags use the supported language[-Script][-REGION] form, e.g. pt-BR or en-US.
#let metadata_of_document_by_language = (
  main_language: (
    language: "pt-BR",
    document_title: (
      text: [Guia de redação],
      subtitle: [trabalho acadêmico],
    ),
    abstract: (
      element_title: [Resumo],
      body: [
        Este exemplo apresenta o uso do `quati-abnt`, modelo de trabalho acadêmico para o Typst segundo as Normas Brasileiras (NBRs) da Associação Brasileira de Normas Técnicas (ABNT).
      ],
      keywords_title: [Palavras-chave],
      keywords: ("modelo", "trabalho acadêmico", "ABNT", "Typst"),
    ),
  ),
  foreign_languages: (
    (
      language: "en-US",
      document_title: (
        text: [Writing guide],
        subtitle: [academic work],
      ),
      abstract: (
        element_title: [Abstract],
        body: [
          This example presents the use of the `quati-abnt`, an academic-work template for Typst according to the Brazilian Norms (NBRs) from the Brazilian Association of Technical Norms (ABNT).
        ],
        keywords_title: [Keywords],
        keywords: ("template", "academic work", "ABNT", "Typst"),
      ),
    ),
  ),
)


// Authors — required.
// Autores — obrigatório.
#let authors = (
  (
    first_name: [Gabriel],
    middle_name: none,
    last_name: [Malosto],
    gender: "m",
  ),
  (
    first_name: [Alice],
    middle_name: [de Exemplo],
    last_name: [Almeida],
    gender: "f",
  ),
)

// Advisors — required. Each record declares whether it is a co-advisor; list order does not determine the role.
// Orientadores — obrigatório. Cada registro declara se é coorientador; a ordem da lista não determina a função.
#let advisors = (
  (
    first_name: [Maria],
    middle_name: [de],
    last_name: [Medeiros],
    gender: "f",
    is_co_advisor: false,
    prefix: [Prof.ª Dr.ª],
    organization: (
      name: [Universidade Federal de Juiz de Fora],
      gender: "f",
    ),
  ),
  (
    first_name: [João],
    middle_name: none,
    last_name: [Jimenez],
    gender: "m",
    is_co_advisor: true,
    prefix: [Prof. Dr.],
    organization: (
      name: [Universidade Federal de Juiz de Fora],
      gender: "f",
    ),
  ),
  (
    first_name: [Ana Paula],
    middle_name: none,
    last_name: [Andrade],
    gender: "f",
    is_co_advisor: true,
    prefix: [Prof.ª Dr.ª],
    organization: (
      name: [Instituto Federal de Educação, Ciência e Tecnologia do Sudeste de Minas Gerais],
      gender: "m",
    ),
  ),
)

// Examination committee — required.
// Banca examinadora — obrigatório.
#let examination_committee = (
  (
    first_name: [Luciano],
    middle_name: [de],
    last_name: [Lopes],
    gender: "m",
    prefix: [Prof. Dr.],
    organization: (
      name: [Universidade Federal de Minas Gerais],
      gender: "f",
    ),
  ),
  (
    first_name: [Renata],
    middle_name: none,
    last_name: [Ribeiro],
    gender: "f",
    prefix: [Prof.ª Dr.ª],
    organization: (
      name: [Universidade Federal de Juiz de Fora],
      gender: "f",
    ),
  ),
)

// Organization — required. Usually the name of the university.
// Organização — obrigatório. Geralmente o nome da universidade.
#let organization = (
  name: [Universidade Federal de Juiz de Fora],
  gender: "f",
)

// Institution — optional. Usually the name of the college or faculty.
// Instituição — opcional. Geralmente o nome da faculdade ou instituto.
#let institution = (
  name: [Instituto de Ciências Exatas],
  gender: "m",
)

// Department — optional.
// Departamento — opcional.
#let department = (
  name: [Departamento de Ciência da Computação],
  gender: "m",
)

// Program — semi-optional. The name of the program or course.
// It will be used in the nature of the work as follows: "apresentado ao Bacharelado em Sistemas de Informação".
// You can leave it empty if you define a custom nature of the work.
//
// Programa — semi-opcional. O nome do programa ou curso.
// Será usado na natureza do trabalho como segue: "apresentado ao Bacharelado em Sistemas de Informação".
// Você pode deixá-lo vazio se definir uma natureza personalizada do trabalho.
#let program = {
  (
    name: [Bacharelado em Sistemas de Informação],
    // name: [Programa de Pós-Graduação em Ciência da Computação]
    gender: "m",
  )
}

// Type of work — required. The type of academic work.
// Tipo de trabalho — obrigatório. O tipo de trabalho acadêmico.
#let type_of_work = {
  (
    name: "Trabalho de Conclusão de Curso",
    gender: "m",
  )
  //   (
  //     name: "Dissertação",
  //     gender: "f",
  //   )
  //   (
  //     name: "Tese",
  //     gender: "f",
  //   )
}

// Degree — semi-optional. The degree being pursued, such as "bacharelado", "especialização", etc.
// Uncomment the desired degree around parentheses and comment the others.
// You can leave it empty if you define a custom nature of the work.
//
// Grau — semi-opcional. O grau que está sendo cursado, como "bacharelado", "especialização", etc.
// Remova a marcação de comentário do grau desejado entre parênteses e comente os outros.
// Você pode deixá-lo vazio se definir uma natureza personalizada do trabalho.
#let degree = (
  // Bacharelado
  (
    name: "bacharelado",
    title: (
      masculine: "bacharel",
      feminine: "bacharela",
    ),
  )
  // Especialização
  // (
  //   name: "especialização",
  //   title: (
  //     masculine: "especialista",
  //     feminine: "especialista",
  //   ),
  // )
  // Licenciatura
  // (
  //   name: "licenciatura",
  //   title: (
  //     masculine: "licenciado",
  //     feminine: "licenciada",
  //   ),
  // )
  // Mestrado
  // (
  //   name: "mestrado",
  //   title: (
  //     masculine: "mestre",
  //     feminine: "mestra",
  //   ),
  // )
  // Doutorado
  // (
  //   name: "doutorado",
  //   title: (
  //     masculine: "doutor",
  //     feminine: "doutora",
  //   ),
  // )
)

// Degree topic — required. The specific topic of which the degree is about.
// It will be used in the nature of the work as follows: "título de bacharel em Sistemas de Informação".
// You can leave it empty if you define a custom nature of the work.
//
// Tópico do curso — obrigatório. O tópico específico sobre o qual o curso versa.
// Será usado na natureza do trabalho como segue: "título de bacharel em Sistemas de Informação".
// Você pode deixá-lo vazio se definir uma natureza personalizada do trabalho.
#let degree_topic = {
  [Sistemas de Informação]
}

// Area of concentration — optional.
// It will be used in the nature of the work as follows: "Área de concentração: Engenharia de Software".
//
// Área de concentração — opcional.
// Será usado na natureza do trabalho como segue: "Área de concentração: Engenharia de Software".
#let area_of_concentration = {
  // [Engenharia de Software]
}

// Address — required. The city where the work is being published.
// Endereço — obrigatório. A cidade onde o trabalho está sendo publicado.
#let address = {
  // If needed, add the state as in [Juiz de Fora, MG]
  // Se necessário, adicione o estado como em [Juiz de Fora, MG]
  [Juiz de Fora]
}

// Year — required. The year of publication.
// Ano — obrigatório. O ano de publicação.
#let year = {
  [2026]
}

// Volume number — optional. If the work is part of a series or collection, specify the volume number.
// Número do volume — opcional. Se o trabalho fizer parte de uma série ou coleção, especifique o número do volume.
#let volume_number = {
  // [1]
}

// Approval date — required.
// Data de aprovação — obrigatório.
#let approval_date = {
  (
    day: [01],
    month: [janeiro],
    year: [2026],
  )
}

// Custom nature of the work — optional.
// If you want to customize the nature of the work, you can do it here.
// If you leave it empty, the default nature will be used.
//
// Natureza personalizada do trabalho — opcional.
// Se você quiser personalizar a natureza do trabalho, pode fazê-lo aqui.
// Se você deixá-la vazia, a natureza padrão será usada.
#let custom_nature = {
  // [
  //   Trabalho apresentado ao Bacharelado em Sistemas de Informação da Universidade Federal de Juiz de Fora como requisito parcial para a aprovação na disciplina de Sistemas de Apoio à Decisão.
  // ]
}

// Complete document metadata.
#let metadata_of_document = (
  ..metadata_of_document_by_language,
  authors: authors,
  advisors: advisors,
  examination_committee: examination_committee,
  organization: organization,
  institution: institution,
  department: department,
  program: program,
  type_of_work: type_of_work,
  degree: degree,
  degree_topic: degree_topic,
  area_of_concentration: area_of_concentration,
  address: address,
  year: year,
  volume_number: volume_number,
  approval_date: approval_date,
  custom_nature: custom_nature,
)
