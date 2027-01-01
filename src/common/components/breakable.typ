// # Breakable Figures. Figuras quebráveis.

#import "validation.typ": require_content


#let breakable(body) = {
  require_content(body, "body")

  [
    // Break only principal figures; nested sub-figures remain indivisible.
    #show figure.where(outlined: true): set block(breakable: true)
    // Keep a top caption with the first fragment of its figure.
    #show figure.caption.where(position: top): set block(sticky: true)

    #body
  ]
}
