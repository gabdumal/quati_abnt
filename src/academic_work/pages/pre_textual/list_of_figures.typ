// # List of figures page. Página da lista de ilustrações.
// NBR 14724:2024 §4.2.1.9.

#import "../../components/list_of_outlines.typ": include_list_of_figures, is_figure_in_outline
#import "../../components/page.typ": include_page_for_pre_textual_list

#let include_page_for_list_of_figures(
  title: "Lista de ilustrações",
  font_family_of_common_text: none,
  print_on_both_sides: false,
) = context {
  let outlined_figures = query(figure).filter(
    figure_element => is_figure_in_outline(
      figure_element,
      exclude_tables: true,
    ),
  )

  if outlined_figures.len() > 0 {
    include_page_for_pre_textual_list(
      include_list_of_figures(
        title: title,
        font_family_of_common_text: font_family_of_common_text,
      ),
      print_on_both_sides: print_on_both_sides,
    )
  }
}
