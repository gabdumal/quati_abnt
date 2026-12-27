// # Acknowledgments. Agradecimentos.
// NBR 6022:2018 5.3.5

#let include_acknowledgements = (
  element_title: "Agradecimentos",
  body,
) => {
  [
    #heading(
      numbering: none,
    )[
      #element_title
    ]
    #body
  ]
}
