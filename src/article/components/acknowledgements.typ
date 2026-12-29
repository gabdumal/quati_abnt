// # Acknowledgments. Agradecimentos.

#import "../../common/components/validation.typ": require_content

#let include_acknowledgements = (
  element_title: "Agradecimentos",
  body,
) => {
  require_content(element_title, "element_title")
  require_content(body, "body")

  [
    #heading(
      numbering: none,
    )[
      #element_title
    ]
    #body
  ]
}
