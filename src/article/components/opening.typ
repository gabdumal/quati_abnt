// # Opening. Abertura.
// NBR 6022:2018 5.1

#import "../../common/components/font_family.typ": (
  font_family_for_common_text_state, font_family_for_highlighted_text_state,
)
#import "../../common/components/title.typ": print_title
#import "../../common/style.typ": (
  font_size_for_common_text, font_size_for_larger_text, leading_for_common_text, leading_for_larger_text,
  spacing_for_common_text, spacing_for_larger_text,
)
#import "../../common/template.typ": should_use_larger_text_instead_of_uppercase_to_highlight_state
#import "people.typ": print_people

#let include_opening = (
  authors: {
    (
      (
        first_name: "Fulano",
        middle_name: none,
        last_name: "Fonseca",
        curriculum: [E-mail: #link("mailto:fulano@email.com").],
      ),
    )
  },
  title_in_main_language: (
    main_title: { "Título do trabalho" },
    subtitle: {
      // "Subtítulo do trabalho"
    },
  ),
  titles_in_foreign_languages: (),
) => context {
  set text(
    font: font_family_for_highlighted_text_state.get(),
  )
  set par(
    first-line-indent: 0cm,
  )

  align(center)[
    #let should_use_larger_text_instead_of_uppercase_to_highlight = should_use_larger_text_instead_of_uppercase_to_highlight_state.get()

    #let size = font_size_for_common_text
    #let leading = leading_for_common_text
    #let spacing = spacing_for_common_text

    #if should_use_larger_text_instead_of_uppercase_to_highlight {
      size = font_size_for_larger_text
      leading = leading_for_larger_text
      spacing = spacing_for_larger_text
    }

    #set text(
      size: size,
    )
    #set par(
      leading: leading,
      spacing: spacing,
    )

    // ## Title. Título.
    #set document(title: {
      set text(size: size)
      print_title(
        main_title: title_in_main_language.main_title,
        subtitle: title_in_main_language.subtitle,
      )
    })
    #title()
    #parbreak()

    // ## Title in foreign language. Título em língua estrangeira.
    #for title_in_foreign_language in titles_in_foreign_languages [
      #print_title(
        main_title: title_in_foreign_language.main_title,
        subtitle: title_in_foreign_language.subtitle,
      )
      #parbreak()
    ]

    #v(spacing_for_common_text)
  ]

  align(right)[
    #print_people(people: authors)
  ]
  parbreak()

  counter(footnote).update(0)
}
