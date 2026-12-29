// # Outline entry. Entrada de sumário.

#let format_entry_of_outline = it => {
  link(
    it.element.location(),
    it.indented(
      it.prefix(),
      sym.dash.em + sym.space + it.inner(),
    ),
  )
}
