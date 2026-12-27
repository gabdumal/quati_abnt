// # Glossary. Glossário.
// NBR 14724:2024 4.2.3.2

#import "../../../common/components/glossary.typ": include_glossary
#import "../../components/heading.typ": not_start_on_new_page
#import "../../components/page.typ": should_consider_only_odd_pages
#import "../../../common/components/validation.typ": require_array, require_boolean, require_content, require_function

#let include_glossary_page(
  disable_back_references: true,
  invisible: false,
  print_gloss: none,
  element_title: "Glossário",
  outlined: true,
  entries: none,
) = context {
  require_array(entries, "entries", allow_empty: false)
  require_boolean(disable_back_references, "disable_back_references")
  require_boolean(invisible, "invisible")
  require_boolean(outlined, "outlined")
  require_content(element_title, "element_title")
  if print_gloss != none { require_function(print_gloss, "print_gloss") }

  let arguments = (
    disable_back_references: disable_back_references,
    invisible: invisible,
    print_gloss: print_gloss,
    element_title: element_title,
    outlined: outlined,
  )

  // If the glossary must not be printed, no page will be crated for it
  if (invisible == true) {
    include_glossary(
      ..arguments,
      entries: entries,
    )
  } else {
    not_start_on_new_page()[
      #page()[
        #include_glossary(
          ..arguments,
          entries: entries,
        )
      ]

      #if not should_consider_only_odd_pages.get() {
        pagebreak(weak: true, to: "odd")
      }
    ]
  }
}
