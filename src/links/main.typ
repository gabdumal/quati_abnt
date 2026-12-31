// # Links. Ligações.

#import "../common/components/validation.typ": require_color, require_content
#import "style.typ": color_of_hyperlinks


// ## Configuration. Configuração.
#let configure(
  color: color_of_hyperlinks,
) = {
  if color != none {
    require_color(color, "color")
  }

  let apply_links = doc => {
    require_content(doc, "doc")

    // ### Links. Ligações.
    show link: it => {
      if color != none {
        set text(fill: color)
        it
      } else {
        it
      }
    }

    // ### Citations. Citações.
    show cite: it => {
      if color != none and it.form != "full" {
        set text(fill: color)
        it
      } else {
        it
      }
    }

    // ### References. Referências.
    show ref: it => {
      if color != none {
        set text(fill: color)
        it
      } else {
        it
      }
    }

    // ### Footnotes. Notas de rodapé.
    show footnote: it => {
      if color != none {
        set text(fill: color)
        it
      } else {
        it
      }
    }

    doc
  }

  (
    apply: apply_links,
  )
}
