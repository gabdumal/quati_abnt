// # Editorial Notes. Notas editoriais.
// Collaboration-only annotations: not an ABNT document element or final-document formatting feature. Their colors, border, and typography are project conventions, not normative page styling.

#import "../common/components/validation.typ": (
  require_any_type, require_array, require_boolean, require_content, require_dictionary_fields, require_font_family,
  require_one_of, require_type,
)


// ## Style. Estilo.
#let fill_of_editorial_note_by_default = oklch(100%, 0, 90deg)
#let border_color_of_editorial_note_by_default = oklch(80.78%, 0, 0deg)
#let border_thickness_of_editorial_note_by_default = 0.125em

#let stroke_from_definition(stroke_definition) = if type(stroke_definition) == dictionary {
  std.stroke(..stroke_definition)
} else {
  stroke(stroke_definition)
}

#let resolve_stroke_properties = stroke_definition => {
  let stroke_properties = stroke_from_definition(stroke_definition)
  let paint_of_stroke = stroke_properties.paint
  let thickness_of_stroke = stroke_properties.thickness

  if paint_of_stroke == auto {
    paint_of_stroke = border_color_of_editorial_note_by_default
  }
  if thickness_of_stroke == auto {
    thickness_of_stroke = border_thickness_of_editorial_note_by_default
  }

  stroke(
    cap: stroke_properties.cap,
    dash: stroke_properties.dash,
    join: stroke_properties.join,
    miter-limit: stroke_properties.miter-limit,
    paint: paint_of_stroke,
    thickness: thickness_of_stroke,
  )
}

#let border_of_editorial_note_by_default = resolve_stroke_properties(
  border_color_of_editorial_note_by_default + border_thickness_of_editorial_note_by_default,
)


// ## Validation. Validação.
#let validate_note_stroke(stroke_definition, validation_path) = {
  require_any_type(
    stroke_definition,
    validation_path,
    (stroke, color, length, gradient, tiling, dictionary),
    "a stroke, color, length, gradient, tiling, or stroke dictionary",
  )
  if type(stroke_definition) == dictionary {
    require_dictionary_fields(
      stroke_definition,
      validation_path,
      (),
      allowed_fields: ("paint", "thickness", "cap", "join", "dash", "miter-limit"),
    )

    let paint = stroke_definition.at("paint", default: auto)
    if paint != auto {
      require_any_type(paint, validation_path + ".paint", (color, gradient, tiling), "a color, gradient, or tiling")
    }

    let thickness = stroke_definition.at("thickness", default: auto)
    if thickness != auto {
      require_type(thickness, validation_path + ".thickness", length, expectation: "auto or a length")
    }

    let cap = stroke_definition.at("cap", default: auto)
    if cap != auto { require_one_of(cap, validation_path + ".cap", ("butt", "round", "square")) }

    let join = stroke_definition.at("join", default: auto)
    if join != auto { require_one_of(join, validation_path + ".join", ("miter", "round", "bevel")) }

    let dash = stroke_definition.at("dash", default: auto)
    if dash != auto and dash != none {
      require_any_type(dash, validation_path + ".dash", (str, array, dictionary), "a dash string, array, or dictionary")
    }

    let miter_limit = stroke_definition.at("miter-limit", default: auto)
    if miter_limit != auto {
      require_any_type(miter_limit, validation_path + ".miter-limit", (int, float), "a number")
    }

    // Construct the stroke to delegate detailed validation to Typst, but do not emit it.
    let _validated_stroke = stroke_from_definition(stroke_definition)
  }
  none
}


#let validate_note_prefixes(prefixes) = {
  if prefixes == none { return none }
  require_array(prefixes, "prefixes")
  for prefix_index in range(prefixes.len()) {
    let note_prefix = prefixes.at(prefix_index)
    let validation_path_of_prefix = "prefixes[" + str(prefix_index) + "]"
    require_dictionary_fields(
      note_prefix,
      validation_path_of_prefix,
      ("body",),
      allowed_fields: ("body", "fill", "stroke"),
    )
    require_content(note_prefix.body, validation_path_of_prefix + ".body")
    let prefix_fill = note_prefix.at("fill", default: none)
    if prefix_fill != none {
      require_any_type(
        prefix_fill,
        validation_path_of_prefix + ".fill",
        (color, gradient, tiling),
        "a color, gradient, or tiling",
      )
    }
    let prefix_stroke = note_prefix.at("stroke", default: none)
    if prefix_stroke != none {
      validate_note_stroke(prefix_stroke, validation_path_of_prefix + ".stroke")
    }
  }
  none
}

#let validate_note_appearance(fill, stroke_definition) = {
  if fill != none {
    require_any_type(fill, "fill", (color, gradient, tiling), "a color, gradient, or tiling")
  }
  if stroke_definition != none {
    validate_note_stroke(stroke_definition, "stroke")
  }
  none
}


// ## Layout. Leiaute.
#let merge_stroke_properties(incoming_stroke, previous_stroke) = stroke(
  cap: if incoming_stroke.cap == auto { previous_stroke.cap } else { incoming_stroke.cap },
  dash: if incoming_stroke.dash == auto { previous_stroke.dash } else { incoming_stroke.dash },
  join: if incoming_stroke.join == auto { previous_stroke.join } else { incoming_stroke.join },
  miter-limit: if incoming_stroke.miter-limit == auto { previous_stroke.miter-limit } else {
    incoming_stroke.miter-limit
  },
  paint: if incoming_stroke.paint == auto { previous_stroke.paint } else { incoming_stroke.paint },
  thickness: if incoming_stroke.thickness == auto { previous_stroke.thickness } else { incoming_stroke.thickness },
)

#let format_note_prefix_box(
  note_prefix,
  fill: none,
) = {
  require_dictionary_fields(note_prefix, "note_prefix", ("body",), allowed_fields: ("body", "fill", "stroke"))
  require_content(note_prefix.body, "note_prefix.body")
  set text(weight: "bold")

  let fill_of_prefix = note_prefix.at("fill", default: none)
  if (fill_of_prefix == none) {
    fill_of_prefix = if fill == none {
      color.luma(95%)
    } else {
      fill.mix(color.luma(95%))
    }
  }

  box(
    fill: fill_of_prefix,
    inset: 0.5em,
    note_prefix.body,
  )
}

#let resolve_stroke_for_note_prefix(
  note_prefix,
  note_stroke: none,
) = {
  let prefix_stroke = note_prefix.at("stroke", default: none)
  if prefix_stroke == none {
    note_stroke
  } else {
    let incoming_stroke = stroke_from_definition(prefix_stroke)
    if note_stroke == none {
      resolve_stroke_properties(incoming_stroke)
    } else {
      merge_stroke_properties(incoming_stroke, note_stroke)
    }
  }
}

#let format_editorial_note_block(
  body,
  visible: true,
  fill: none,
  font_family: none,
  prefixes: none,
  stroke: none,
) = {
  require_content(body, "body")
  require_boolean(visible, "visible")
  if font_family != none { require_font_family(font_family, "font_family") }
  validate_note_appearance(fill, stroke)
  validate_note_prefixes(prefixes)

  if visible {
    block(
      breakable: false,
      clip: true,
      fill: fill,
      radius: 0.5em,
      stroke: stroke,
      above: auto,
      below: auto,
      {
        set text(font: font_family) if font_family != none

        grid(
          rows: 2,

          if (prefixes != none) {
            let prefix_boxes = prefixes.map(
              note_prefix => {
                let stroke_of_prefix_box = resolve_stroke_for_note_prefix(
                  note_prefix,
                  note_stroke: stroke,
                )
                grid.cell(
                  stroke: stroke_of_prefix_box,
                  inset: if stroke_of_prefix_box == none { 0pt } else { stroke_of_prefix_box.thickness / 2 },
                  format_note_prefix_box(
                    fill: fill,
                    note_prefix,
                  ),
                )
              },
            )

            grid(
              columns: prefix_boxes.len(),
              gutter: border_thickness_of_editorial_note_by_default,
              ..prefix_boxes,
            )
          },

          block(
            inset: 0.5em,
            body,
          ),
        )
      },
    )
  }
}


// ## Configuration. Configuração.
#let configure(
  font_family: none,
  visible: true,
) = {
  if font_family != none {
    require_font_family(font_family, "font_family")
  }
  require_boolean(visible, "visible")

  // ### Components. Componentes.
  let editorial_note = (
    body,
    fill: fill_of_editorial_note_by_default,
    prefixes: none,
    stroke: border_of_editorial_note_by_default,
  ) => {
    validate_note_appearance(fill, stroke)
    validate_note_prefixes(prefixes)
    require_content(body, "body")

    let stroke_for_editorial_note = if stroke == none {
      none
    } else {
      resolve_stroke_properties(stroke)
    }

    format_editorial_note_block(
      body,
      visible: visible,
      fill: fill,
      font_family: font_family,
      prefixes: prefixes,
      stroke: stroke_for_editorial_note,
    )
  }

  let create_status_note = (
    body,
    fill: fill_of_editorial_note_by_default,
    prefixes: none,
    label: "NOTA",
    stroke: border_of_editorial_note_by_default,
  ) => {
    require_content(label, "label")

    let prefix_for_note_status = (body: label)
    let prefixes_to_include = if prefixes == none { () } else { prefixes }
    editorial_note(
      fill: fill,
      prefixes: (
        ..prefixes_to_include,
        prefix_for_note_status,
      ),
      stroke: stroke,
      body,
    )
  }

  let make_status_note = (
    label: none,
    fill: none,
    stroke: none,
  ) => (
    body,
    prefixes: none,
  ) => create_status_note(
    body,
    fill: fill,
    prefixes: prefixes,
    label: label,
    stroke: stroke,
  )

  let color_of_todo_note = oklch(91.95%, 0.117, 93.14deg)
  let color_of_progress_note = oklch(90.73%, 0.142, 115.79deg)
  let color_of_done_note = oklch(85.66%, 0.082, 235.93deg)
  let color_of_open_discussion_note = oklch(78.14%, 0.117, 248.13deg)
  let color_of_closed_discussion_note = oklch(78.14%, 0.05, 248.13deg)

  let todo_note = make_status_note(
    label: "AFAZER",
    fill: color_of_todo_note,
    stroke: color_of_todo_note.saturate(75%),
  )
  let progress_note = make_status_note(
    label: "PROGRESSO",
    fill: color_of_progress_note,
    stroke: color_of_progress_note.saturate(90%).darken(5%),
  )
  let done_note = make_status_note(
    label: "FEITO",
    fill: color_of_done_note,
    stroke: color_of_done_note.saturate(75%),
  )
  let open_discussion_note = make_status_note(
    label: "ABERTO",
    fill: color_of_open_discussion_note,
    stroke: color_of_open_discussion_note.saturate(75%),
  )
  let closed_discussion_note = make_status_note(
    label: "FECHADO",
    fill: color_of_closed_discussion_note,
    stroke: color_of_closed_discussion_note.saturate(25%),
  )

  (
    components: (
      closed_discussion_note: closed_discussion_note,
      create_status_note: create_status_note,
      done_note: done_note,
      editorial_note: editorial_note,
      open_discussion_note: open_discussion_note,
      progress_note: progress_note,
      todo_note: todo_note,
    ),
  )
}
