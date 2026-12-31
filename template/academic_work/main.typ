// # Academic Work. Trabalho Acadêmico.
// NBR 14724:2024.

#import "packages.typ": *
#import "components.typ": *
#import "profile.typ": apply_bibliography, apply_footnotes, apply_links, apply_quotes, template
#import "data/data.typ": metadata_of_document
#import "data/glossary.typ": all_glossary_entries


// ## Glossary. Glossário.
#show: glossarium.make-glossary
#glossarium.register-glossary(all_glossary_entries)


// ## Template. Modelo.
#show: apply_bibliography
#show: apply_footnotes
#show: apply_quotes
#show: apply_links
#show: template(
  metadata: metadata_of_document,
)


// ## Content. Conteúdo.

// ### External elements. Elementos externos.
#include "content/external.typ"

// ### Pre-textual elements. Elementos pré-textuais.
#include "content/pre_textual.typ"

// ### Textual elements. Elementos textuais.
#include "content/textual/main.typ"

// ### Bibliography. Referências.
#bibliography("data/bibliography.bib")

// ### Post-textual elements. Elementos pós-textuais.
#include "content/post_textual.typ"
