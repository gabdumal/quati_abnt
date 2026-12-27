// # Note. Nota.

#import "../common/style.typ": font_family_sans, simple_spacing_for_smaller_text
#import "../common/components/validation.typ": (
  require_array, require_boolean, require_content, require_dictionary_fields, require_font_family,
  require_optional_paint, require_optional_stroke,
)


// ## States. Estados.
#let font_family_for_notes_state = state("quati_abnt_font_family_for_notes", font_family_sans)
#let should_display_notes_state = state("quati_abnt_should_display_notes", true)


// ## Style. Estilo.
#let color_of_fill_of_notes = oklch(100%, 0, 90deg)
#let paint_of_stroke_of_notes = oklch(80.78%, 0, 0deg)
#let thickness_of_stroke_of_notes = 0.125em

#let handle_stroke = stroke_definition => {
  let converted_stroke = stroke(stroke_definition)
  let paint = converted_stroke.paint
  let thickness = converted_stroke.thickness

  if (paint == auto) {
    paint = paint_of_stroke_of_notes
  }
  if (thickness == auto) {
    thickness = thickness_of_stroke_of_notes
  }

  stroke(
    cap: converted_stroke.cap,
    dash: converted_stroke.dash,
    join: converted_stroke.join,
    miter-limit: converted_stroke.miter-limit,
    paint: paint,
    thickness: thickness,
  )
}

#let stroke_of_notes = handle_stroke(
  paint_of_stroke_of_notes + thickness_of_stroke_of_notes,
)

#let validate_note_prefixes(prefixes, argument_name: "prefixes") = {
  if prefixes == none { return none }
  require_array(prefixes, argument_name)
  for index in range(prefixes.len()) {
    let prefix = prefixes.at(index)
    let prefix_argument = argument_name + "[" + str(index) + "]"
    require_dictionary_fields(
      prefix,
      prefix_argument,
      ("body",),
      allowed_fields: ("body", "fill", "stroke"),
    )
    require_content(prefix.body, prefix_argument + ".body")
    if "fill" in prefix {
      require_optional_paint(prefix.fill, prefix_argument + ".fill")
    }
    if "stroke" in prefix {
      require_optional_stroke(prefix.stroke, prefix_argument + ".stroke")
    }
  }
  none
}

#let validate_note_style(fill, stroke, argument_prefix: "") = {
  require_optional_paint(fill, argument_prefix + "fill")
  require_optional_stroke(stroke, argument_prefix + "stroke")
}


// ## Layout. Leiaute.
#let join_strokes = (
  new_stroke: none,
  old_stroke: stroke_of_notes,
) => {
  let cap = if (new_stroke.cap == none) {
    old_stroke.cap
  } else {
    new_stroke.cap
  }

  let dash = if (new_stroke.dash == none) {
    old_stroke.dash
  } else {
    new_stroke.dash
  }

  let join = if (new_stroke.join == none) {
    old_stroke.join
  } else {
    new_stroke.join
  }

  let miter-limit = if (new_stroke.miter-limit == none) {
    old_stroke.miter-limit
  } else {
    new_stroke.miter-limit
  }

  let paint = if (new_stroke.paint == none) {
    old_stroke.paint
  } else {
    new_stroke.paint
  }

  let thickness = if (new_stroke.thickness == none) {
    old_stroke.thickness
  } else {
    new_stroke.thickness
  }

  stroke(
    cap: cap,
    dash: dash,
    join: join,
    miter-limit: miter-limit,
    paint: paint,
    thickness: thickness,
  )
}

#let box_of_prefix = (
  fill_of_note: none,
  prefix: (
    body: none,
    fill: none,
    stroke: none,
  ),
) => {
  set text(weight: "bold")

  let fill_of_prefix = if (
    prefix.keys().contains("fill")
  ) {
    prefix.fill
  } else {
    none
  }
  if (fill_of_prefix == none) {
    fill_of_prefix = if fill_of_note == none {
      color.luma(95%)
    } else {
      fill_of_note.mix(color.luma(95%))
    }
  }

  box(
    fill: fill_of_prefix,
    inset: 0.5em,
    prefix.body,
  )
}


#let get_stroke_of_prefix = (
  prefix: none,
  stroke_of_note: none,
) => {
  let stroke_of_prefix = prefix.at("stroke", default: none)
  if stroke_of_prefix != none {
    handle_stroke(stroke_of_prefix)
  } else if stroke_of_note == none {
    none
  } else {
    handle_stroke(join_strokes(
      old_stroke: stroke_of_note,
      new_stroke: stroke(paint: stroke_of_note.paint),
    ))
  }
}

#let block_of_note(
  fill: none,
  prefixes: none,
  stroke: none,
  it,
) = context {
  validate_note_style(fill, stroke)
  validate_note_prefixes(prefixes)
  require_content(it, "body")

  if (should_display_notes_state.get() == true) {
    set text(
      font: font_family_for_notes_state.get(),
    )
    set par(first-line-indent: 0cm)
    block(
      breakable: false,
      clip: true,
      fill: fill,
      radius: 0.5em,
      stroke: stroke,

      grid(
        rows: 2,

        if (prefixes != none) {
          let handled_prefixes = prefixes

          set par(
            spacing: simple_spacing_for_smaller_text,
          )

          let boxes_of_prefixes = handled_prefixes.map(
            prefix => {
              let stroke_of_prefix = get_stroke_of_prefix(
                prefix: prefix,
                stroke_of_note: stroke,
              )
              grid.cell(
                stroke: stroke_of_prefix,
                inset: if stroke_of_prefix == none { 0pt } else { stroke_of_prefix.thickness / 2 },
                box_of_prefix(
                  fill_of_note: fill,
                  prefix: prefix,
                ),
              )
            },
          )

          grid(
            columns: boxes_of_prefixes.len(),
            gutter: thickness_of_stroke_of_notes,
            ..boxes_of_prefixes,
          )
        },

        block(
          inset: 0.5em,
          it,
        ),
      ),
    )
  }
}


// ## Components. Componentes.
#let editor_note = (
  fill: color_of_fill_of_notes,
  prefixes: none,
  stroke: stroke_of_notes,
  it,
) => {
  validate_note_style(fill, stroke)
  validate_note_prefixes(prefixes)
  require_content(it, "body")

  let normalized_stroke = if stroke == none { none } else { handle_stroke(stroke) }
  block_of_note(
    fill: fill,
    prefixes: prefixes,
    stroke: normalized_stroke,
    it,
  )
}

#let create_status_note = (
  fill: color_of_fill_of_notes,
  prefixes: none,
  status: "NOTA",
  stroke: stroke_of_notes,
  it,
) => {
  validate_note_style(fill, stroke)
  validate_note_prefixes(prefixes)
  require_content(status, "status")
  require_content(it, "body")

  let prefix_of_status = (body: status)
  let previous_prefixes = if prefixes == none { () } else { prefixes }

  editor_note(
    fill: fill,
    prefixes: (
      ..previous_prefixes,
      prefix_of_status,
    ),
    stroke: stroke,
    it,
  )
}

#let todo_note = (
  prefixes: none,
  it,
) => {
  let color = oklch(91.95%, 0.117, 93.14deg)
  create_status_note(
    fill: color,
    prefixes: prefixes,
    status: "AFAZER",
    stroke: color.saturate(75%),
    it,
  )
}

#let progress_note = (
  prefixes: none,
  it,
) => {
  let color = oklch(90.73%, 0.142, 115.79deg)
  create_status_note(
    fill: color,
    prefixes: prefixes,
    status: "PROGRESSO",
    stroke: color.saturate(90%).darken(5%),
    it,
  )
}

#let done_note = (
  prefixes: none,
  it,
) => {
  let color = oklch(85.66%, 0.082, 235.93deg)
  create_status_note(
    fill: color,
    status: "FEITO",
    prefixes: prefixes,
    stroke: color.saturate(75%),
    it,
  )
}

#let open_discussion_note = (
  prefixes: none,
  it,
) => {
  let color = oklch(78.14%, 0.117, 248.13deg)
  create_status_note(
    fill: color,
    status: "ABERTO",
    prefixes: prefixes,
    stroke: color.saturate(75%),
    it,
  )
}

#let closed_discussion_note = (
  prefixes: none,
  it,
) => {
  let color = oklch(78.14%, 0.05, 248.13deg)
  create_status_note(
    fill: color,
    status: "FECHADO",
    prefixes: prefixes,
    stroke: color.saturate(25%),
    it,
  )
}


// ## Template. Modelo.
#let template(
  doc,
  // Font family.
  font_family_for_notes: font_family_sans,
  // Whether to display editor notes.
  should_display_notes: true,
) = {
  require_content(doc, "doc")
  require_boolean(should_display_notes, "should_display_notes")
  require_font_family(font_family_for_notes, "font_family_for_notes")

  font_family_for_notes_state.update(font_family_for_notes)
  should_display_notes_state.update(should_display_notes)

  doc
}
