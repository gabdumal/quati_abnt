// # Supplementary material. Material suplementar.

#import "../common/components/validation.typ": (
  require_boolean, require_content, require_label_or_none, require_string, require_type,
)

// NBR 14724:2024 §§4.2.3.3–4 and NBR 15287:2025 §§4.2.3.3–4 define appendix/annex labels, letter sequences, dashes, titles, and primary-section emphasis.
// NBR 6022:2018 §§5.3.3–5.3.4 also require centering. NBR 6029:2023 §§4.2.3.4–5 allows the single-item form; `lettered: false` selects it.
#let counter_of_appendices = counter("quati_abnt_appendices")
#let counter_of_annexes = counter("quati_abnt_annexes")

#let include_supplementary_material(
  body,
  designation: none,
  numbering_counter: none,
  title: none,
  label: none,
  lettered: true,
) = {
  require_content(body, "body")
  require_string(designation, "designation")
  require_type(numbering_counter, "numbering_counter", counter, expectation: "a Typst counter")
  require_content(title, "title")
  require_label_or_none(label, "label")
  require_boolean(lettered, "lettered")

  [
    #if lettered {
      numbering_counter.step()
    }
    #context [
      #let heading_prefix = if lettered {
        [#designation #numbering_counter.display("A")]
      } else {
        designation
      }
      #heading(
        level: 1,
        numbering: none,
        outlined: true,
        bookmarked: true,
      )[#heading_prefix #sym.dash.em #title]#label
    ]
    #body
  ]
}

// NBR 14724:2024 §4.2.3.3; NBR 15287:2025 §4.2.3.3; NBR 6022:2018 §5.3.3.
#let include_appendix(
  body,
  title: none,
  label: none,
  lettered: true,
) = include_supplementary_material(
  body,
  designation: "APÊNDICE",
  numbering_counter: counter_of_appendices,
  title: title,
  label: label,
  lettered: lettered,
)

// NBR 14724:2024 §4.2.3.4; NBR 15287:2025 §4.2.3.4; NBR 6022:2018 §5.3.4.
#let include_annex(
  body,
  title: none,
  label: none,
  lettered: true,
) = include_supplementary_material(
  body,
  designation: "ANEXO",
  numbering_counter: counter_of_annexes,
  title: title,
  label: label,
  lettered: lettered,
)
