// # Acknowledgments. Agradecimentos.

#import "../../common/components/validation.typ": require_content

#let include_acknowledgements = (
  body,
  title: "Agradecimentos",
) => {
  require_content(title, "title")
  require_content(body, "body")

  [
    #heading(
      numbering: none,
      title,
    )
    #body
  ]
}
