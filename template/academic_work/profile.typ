// # Academic-work profile configuration. Configuração do perfil de trabalho acadêmico.

#import "packages.typ": quati-abnt
#import "data/data.typ": metadata_of_document


// ## Editorial notes. Notas editoriais.
#let quati_abnt_editorial_notes = quati-abnt.editorial_notes.configure(
  font_family: quati-abnt.common.style.font_family_of_sans_serif_text,
  visible: true,
)


// ## Bibliography. Referências.
#let quati_abnt_bibliography = quati-abnt.bibliography.configure()
#let apply_bibliography = quati_abnt_bibliography.apply


// ## Quotes. Citações.
#let quati_abnt_quotes = quati-abnt.quotes.configure()
#let apply_quotes = quati_abnt_quotes.apply


// ## Footnotes. Notas de rodapé.
#let quati_abnt_footnotes = quati-abnt.footnotes.configure()
#let apply_footnotes = quati_abnt_footnotes.apply


// ## Links. Ligações.
#let quati_abnt_links = quati-abnt.links.configure(
  color: quati-abnt.links.style.color_of_hyperlinks,
)
#let apply_links = quati_abnt_links.apply


// ## Template. Modelo.
#let template = quati-abnt.academic_work.configure(
  metadata: metadata_of_document,
  // Choose `uppercase` or `larger` for the main heading treatment.
  heading_emphasis: "uppercase",
  // Set this option to true when the document is prepared for printing on both sides.
  print_on_both_sides: false,
  // Set the logical page number assigned to the title page.
  first_page_number: 1,
  // Set this option to true to display page numbers in the header.
  page_numbering_enabled: true,
  // Uncomment an option to override its profile default.
  // base_font_size: 12pt,
  // font_family_of_common_text: "Liberation Serif",
  // font_family_of_highlighted_text: "Liberation Sans",
  // font_family_of_math_text: "New Computer Modern",
  // font_family_of_math_equations: "New Computer Modern Math",
  // font_family_of_monospaced_text: "Liberation Mono",
  // line_leading_of_body: 0.975em,
  // paragraph_spacing_of_body: 0.975em,
  // scale_of_margin_of_heading_block: 1.5,
)
#let apply_template = template.apply
