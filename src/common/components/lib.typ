// # Components. Componentes.

#import "abstract.typ": include_abstract_for_document
#import "document_metadata.typ": (
  abstract_for_language, apply_language_to_content, metadata_for_language_tag, validate_metadata_for_document,
)
#import "annex.typ": include_annex_for_document
#import "appendix.typ": include_appendix_for_document
#import "equation.typ": equation
#import "figure.typ": format_figure_for_document
#import "foreign_text.typ": format_text_for_foreign_language
#import "gender.typ": ending_for_gender
#import "glossary.typ": include_glossary_for_document, prepare_entries_for_glossary
#import "source.typ": source_for_author_created_content
#import "table.typ": format_table_for_document
#import "terms.typ": term_from_list
#import "text.typ": capitalize_first_letter_of_content
#import "title.typ": content_for_title, print_title_for_document
