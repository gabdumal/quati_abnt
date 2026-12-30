// # Components. Componentes.

#import "abstract.typ": include_abstract
#import "document_metadata.typ": (
  abstract_for_language, apply_language_to_content, metadata_for_language_tag, validate_metadata,
)
#import "equation.typ": equation
#import "figure.typ": format_figure
#import "foreign_text.typ": format_text_for_foreign_language
#import "gender.typ": ending_for_gender
#import "glossary.typ": include_glossary, prepare_entries_for_glossary
#import "source.typ": source_for_author_created_content
#import "table.typ": format_table
#import "terms.typ": term_from_list
#import "text.typ": capitalize_first_letter_of_content
#import "title.typ": content_for_title, print_title
