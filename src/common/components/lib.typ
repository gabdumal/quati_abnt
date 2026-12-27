// # Components. Componentes.

#import "abstract.typ": include_abstract
#import "document_metadata.typ": (
  get_abstract_for_language, parse_language_tag, validate_document_metadata, with_language,
)
#import "annex.typ": include_annex
#import "appendix.typ": include_appendix
#import "equation.typ": equation
#import "figure.typ": describe_figure
#import "foreign_text.typ": foreign_text
#import "gender.typ": get_gender_ending
#import "glossary.typ": include_glossary, prepare_glossary_entries
#import "source.typ": source_for_content_created_by_authors
#import "table.typ": format_table
#import "terms.typ": get_term_in_list
#import "text.typ": capitalize_first_letter
#import "title.typ": get_title_content, print_title, print_title_entry
