// # Acknowledgments. Agradecimentos.

#import "../../common/components/validation.typ": require_content

#let include_acknowledgements = (
  title: "Agradecimentos",
  it,
) => {
  require_content(title, "title")
  require_content(it, "it")

  [
    #heading(
      numbering: none,
      title,
    )
    #it
  ]
}
