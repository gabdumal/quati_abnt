// # Links. Ligações.

#import "../common/components/validation.typ": require_color, require_content
#import "style.typ": color_of_links


// ## Configuration. Configuração.
#let configure(
  color_of_links: color_of_links,
) = {
  if color_of_links != none { require_color(color_of_links, "color_of_links") }

  doc => {
    require_content(doc, "doc")

    // ### Links. Ligações.
    show link: it => {
      if color_of_links != none {
        set text(fill: color_of_links)
        it
      } else {
        it
      }
    }

    // ### Citations. Citações.
    show cite: it => {
      if color_of_links != none and it.form != "full" {
        set text(fill: color_of_links)
        it
      } else {
        it
      }
    }

    // ### References. Referências.
    show ref: it => {
      if color_of_links != none {
        set text(fill: color_of_links)
        it
      } else {
        it
      }
    }

    // ### Footnotes. Notas de rodapé.
    show footnote: it => {
      if color_of_links != none {
        set text(fill: color_of_links)
        it
      } else {
        it
      }
    }

    doc
  }
}
