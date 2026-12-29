// # Pre-textual elements. Elementos pré-textuais.
// NBR 14724:2024 4.2.1

#import "../data/data.typ": (
  address, advisors, approval_date, area_of_concentration, authors, custom_nature, degree, degree_topic,
  metadata_of_document, examination_committee, institution, organization, program, type_of_work, volume_number, year,
)
#import "../data/glossary.typ": abbreviation_entries, symbol_entries
#import "../packages.typ": (
  quati-abnt.academic_work.pages.include_page_for_acknowledgments, quati-abnt.academic_work.pages.include_page_for_approval,
  quati-abnt.academic_work.pages.include_page_for_cataloging_in_publication,
  quati-abnt.academic_work.pages.include_page_for_custom_cataloging_in_publication,
  quati-abnt.academic_work.pages.include_page_for_dedication, quati-abnt.academic_work.pages.include_page_for_epigraph,
  quati-abnt.academic_work.pages.include_page_for_errata, quati-abnt.academic_work.pages.include_page_for_list_of_abbreviations,
  quati-abnt.academic_work.pages.include_page_for_list_of_figures,
  quati-abnt.academic_work.pages.include_page_for_list_of_symbols,
  quati-abnt.academic_work.pages.include_page_for_list_of_tables, quati-abnt.academic_work.pages.include_page_for_outline,
  quati-abnt.academic_work.pages.include_page_for_title,
)


// ====================
// ## Title page. Folha de rosto.
// NBR 14724:2024 4.2.1.1.1

#include_page_for_title(
  publication_address: address,
  advisors: advisors,
  area_of_concentration: area_of_concentration,
  authors: authors,
  metadata: metadata_of_document,
  custom_nature: custom_nature,
  topic: degree_topic,
  degree: degree,
  organization: organization,
  program: program,
  type_of_work: type_of_work,
  volume_number: volume_number,
  publication_year: year,
)

// ====================


// ====================
// ## Cataloging-in-publication. Ficha catalográfica.
// NBR 14724:2024 4.2.1.1.2

// This is just an example for the cataloging in publication. When your institution provides you with the final file, you must use the command `include_page_for_custom_cataloging_in_publication`, filling it with the command `image` and with the path to the file. Then, remove the command `include_page_for_cataloging_in_publication` below.
//
// Este é apenas um exemplo para a ficha catalográfica. Quando sua instituição fornecer o arquivo final, você deve usar o comando `include_page_for_custom_cataloging_in_publication`, preenchendo-o com o comando `image` e com caminho para o arquivo. Então, remova o comando `include_page_for_cataloging_in_publication` abaixo.

#include_page_for_cataloging_in_publication(
  publication_address: address,
  advisors: advisors,
  authors: authors,
  degree: degree,
  metadata: metadata_of_document,
  institution: institution,
  organization: organization,
  program: program,
  type_of_work: type_of_work,
  volume_number: volume_number,
  publication_year: year,
)

// If you have a file to import, use the command below.
// Se você tem um arquivo para importar, use o comando abaixo.

// #include_page_for_custom_cataloging_in_publication(image("../assets/documents/ficha_catalografica.pdf"))

// ====================


// ====================
// ## Errata. Errata.
// NBR 14724:2024 4.2.1.2

// If there is not anything to correct, you can just remove the following block.
//
// Se não houver alguma correção a fazer, você pode apenas remover o bloco a seguir.

#include_page_for_errata()[
  #lorem(50)
]

// ====================


// ====================
// ## Approval page. Folha de aprovação.
// NBR 14724:2024 4.2.1.3

#include_page_for_approval(
  publication_address: address,
  advisors: advisors,
  approval_date: approval_date,
  area_of_concentration: area_of_concentration,
  authors: authors,
  custom_nature: custom_nature,
  topic: degree_topic,
  degree: degree,
  examination_committee: examination_committee,
  metadata: metadata_of_document,
  organization: organization,
  program: program,
  type_of_work: type_of_work,
  volume_number: volume_number,
  publication_year: year,
)

// ====================


// ====================
// ## Dedication. Dedicatória.
// NBR 14724:2024 4.2.1.4, NBR 14724:2024 5.2.4

// If there is not any dedication, you can just remove the following block.
//
// Se não houver alguma dedicatória a fazer, você pode apenas remover o bloco a seguir.

#include_page_for_dedication()[
  Dedicamos este trabalho àqueles que contribuem com a organização e com o compartilhamento da informação, sobretudo àqueles que o fazem de forma livre e cooperativa.
]

// ====================


// ====================
// ## Acknowledgments. Agradecimentos.
// NBR 14724:2024 4.2.1.6

// If there is not any acknowledgments, you can just remove the following block.
//
// Se não houver algum agradecimento a fazer, você pode apenas remover o bloco a seguir.

#include_page_for_acknowledgments()[
  Agradecemos ao Grupo de Educação Tutorial em Sistemas de Informação (GetSi) da Universidade Federal de Juiz de Fora (UFJF) por prover bolsas de apoio na graduação que possibilitaram a realização deste trabalho.
]

// ====================


// ====================
// ## Epigraph. Epígrafe.
// NBR 14724:2024 4.2.1.6

// If there is not any epigraph, you can just remove the following block.
//
// Se não houver alguma epígrafe a fazer, você pode apenas remover o bloco a seguir.

#{
  set par(first-line-indent: 0cm)
  include_page_for_epigraph(
    quote(
      attribution: [@dumont:1918:o_que_eu_vi_o_que_nós_veremos[p.
          15].],
      block: true,
    )[

      --- Quero um balão de cem metros cúbicos.

      Grande espanto!
      Creio mesmo que pensaram que eu era doido.
      Alguns meses depois, o "Brasil", com grande espanto de todos os entendidos, atravessava Paris, lindo na sua transparência, como uma grande bola de sabão
    ],
  )
}

// ====================


// ====================

#include "abstract.typ"

// ====================


// ====================
// ## List of figures. Lista de ilustrações.
// NBR 14724:2024 4.2.1.9

#context {
  if counter(figure).final().first() > 0 {
    include_page_for_list_of_figures()
  }
}

// ====================


// ====================
// ## List of tables. Lista de tabelas.
// NBR 14724:2024 4.2.1.10

#context {
  if counter(table).final().first() > 0 {
    include_page_for_list_of_tables()
  }
}
// ====================


// ====================
// ## Abbreviations. Lista de abreviaturas e siglas.
// NBR 14724:2024 4.2.1.11

#if (abbreviation_entries.len() > 0) {
  include_page_for_list_of_abbreviations(
    entries: abbreviation_entries,
  )
}
// ====================


// ====================
// ## List of symbols. Lista de símbolos.
// NBR 14724:2024 4.2.1.12

#if (symbol_entries.len() > 0) {
  include_page_for_list_of_symbols(
    entries: symbol_entries,
  )
}
// ====================


// ====================
// ## Outline. Sumário.
// NBR 6027:2012, NBR 14724:2024 4.2.1.13

#include_page_for_outline()

// ====================
