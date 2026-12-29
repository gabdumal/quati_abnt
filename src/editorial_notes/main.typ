// # Editorial Notes. Notas editoriais.

#import "../common/components/validation.typ": (
  require_array, require_boolean, require_content, require_dictionary_fields, require_font_family,
  require_optional_paint, require_optional_stroke,
)


// ## Style. Estilo.
#let fill_of_default_editorial_note = oklch(100%, 0, 90deg)
#let border_color_of_default_editorial_note = oklch(80.78%, 0, 0deg)
#let border_thickness_of_default_editorial_note = 0.125em

#let resolve_stroke_properties = stroke_definition => {
  let stroke_properties = stroke(stroke_definition)
  let paint_of_stroke = stroke_properties.paint
  let thickness_of_stroke = stroke_properties.thickness

  if paint_of_stroke == auto {
    paint_of_stroke = border_color_of_default_editorial_note
  }
  if thickness_of_stroke == auto {
    thickness_of_stroke = border_thickness_of_default_editorial_note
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

#let border_of_default_editorial_note = resolve_stroke_properties(
  border_color_of_default_editorial_note + border_thickness_of_default_editorial_note,
)


// ## Validation. Validação.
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
    if "fill" in note_prefix {
      require_optional_paint(note_prefix.fill, validation_path_of_prefix + ".fill")
    }
    if "stroke" in note_prefix {
      require_optional_stroke(note_prefix.stroke, validation_path_of_prefix + ".stroke")
    }
  }
  none
}

#let validate_note_appearance(fill, stroke) = {
  require_optional_paint(fill, "fill")
  require_optional_stroke(stroke, "stroke")
}

// ## Layout. Leiaute.
#let merge_stroke_properties = (
  incoming_stroke: none,
  previous_stroke: border_of_default_editorial_note,
) => {
  let cap_of_stroke = if incoming_stroke.cap == none {
    previous_stroke.cap
  } else {
    incoming_stroke.cap
  }

  let dash_pattern_of_stroke = if incoming_stroke.dash == none {
    previous_stroke.dash
  } else {
    incoming_stroke.dash
  }

  let join_of_stroke = if incoming_stroke.join == none {
    previous_stroke.join
  } else {
    incoming_stroke.join
  }

  let miter_limit_of_stroke = if incoming_stroke.miter-limit == none {
    previous_stroke.miter-limit
  } else {
    incoming_stroke.miter-limit
  }

  let paint_of_stroke = if incoming_stroke.paint == none {
    previous_stroke.paint
  } else {
    incoming_stroke.paint
  }

  let thickness_of_stroke = if incoming_stroke.thickness == none {
    previous_stroke.thickness
  } else {
    incoming_stroke.thickness
  }

  stroke(
    cap: cap_of_stroke,
    dash: dash_pattern_of_stroke,
    join: join_of_stroke,
    miter-limit: miter_limit_of_stroke,
    paint: paint_of_stroke,
    thickness: thickness_of_stroke,
  )
}

#let format_note_prefix_box = (
  fill: none,
  note_prefix: (
    body: none,
    fill: none,
    stroke: none,
  ),
) => {
  set text(weight: "bold")

  let fill_of_prefix = if (
    note_prefix.keys().contains("fill")
  ) {
    note_prefix.fill
  } else {
    none
  }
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


#let resolve_stroke_for_note_prefix = (
  note_prefix: none,
  note_stroke: none,
) => {
  let stroke_definition_of_prefix = note_prefix.at("stroke", default: none)
  if stroke_definition_of_prefix != none {
    resolve_stroke_properties(stroke_definition_of_prefix)
  } else if note_stroke == none {
    none
  } else {
    resolve_stroke_properties(merge_stroke_properties(
      previous_stroke: note_stroke,
      incoming_stroke: stroke(paint: note_stroke.paint),
    ))
  }
}

#let format_editorial_note_block(
  visible: true,
  fill: none,
  font_family: none,
  prefixes: none,
  stroke: none,
  it,
) = {
  if visible {
    block(
      breakable: false,
      clip: true,
      fill: fill,
      radius: 0.5em,
      stroke: stroke,
      {
        set text(font: font_family) if font_family != none

        grid(
          rows: 2,

          if (prefixes != none) {
            let prefix_boxes = prefixes.map(
              note_prefix => {
                let stroke_of_prefix_box = resolve_stroke_for_note_prefix(
                  note_prefix: note_prefix,
                  note_stroke: stroke,
                )
                grid.cell(
                  stroke: stroke_of_prefix_box,
                  inset: if stroke_of_prefix_box == none { 0pt } else { stroke_of_prefix_box.thickness / 2 },
                  format_note_prefix_box(
                    fill: fill,
                    note_prefix: note_prefix,
                  ),
                )
              },
            )

            grid(
              columns: prefix_boxes.len(),
              gutter: border_thickness_of_default_editorial_note,
              ..prefix_boxes,
            )
          },

          block(
            inset: 0.5em,
            it,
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
    fill: fill_of_default_editorial_note,
    prefixes: none,
    stroke: border_of_default_editorial_note,
    it,
  ) => {
    validate_note_appearance(fill, stroke)
    validate_note_prefixes(prefixes)
    require_content(it, "it")

    let stroke_for_editorial_note = if stroke == none { none } else { resolve_stroke_properties(stroke) }
    format_editorial_note_block(
      visible: visible,
      fill: fill,
      font_family: font_family,
      prefixes: prefixes,
      stroke: stroke_for_editorial_note,
      it,
    )
  }

  let create_note_for_status = (
    fill: fill_of_default_editorial_note,
    prefixes: none,
    label: "NOTA",
    stroke: border_of_default_editorial_note,
    it,
  ) => {
    validate_note_appearance(fill, stroke)
    validate_note_prefixes(prefixes)
    require_content(label, "label")
    require_content(it, "it")

    let prefix_for_note_status = (body: label)
    let prefixes_to_include = if prefixes == none { () } else { prefixes }
    editorial_note(
      fill: fill,
      prefixes: (
        ..prefixes_to_include,
        prefix_for_note_status,
      ),
      stroke: stroke,
      it,
    )
  }

  let todo_note = (
    prefixes: none,
    it,
  ) => {
    let color_for_note_status = oklch(91.95%, 0.117, 93.14deg)
    create_note_for_status(
      fill: color_for_note_status,
      prefixes: prefixes,
      label: "AFAZER",
      stroke: color_for_note_status.saturate(75%),
      it,
    )
  }

  let progress_note = (
    prefixes: none,
    it,
  ) => {
    let color_for_note_status = oklch(90.73%, 0.142, 115.79deg)
    create_note_for_status(
      fill: color_for_note_status,
      prefixes: prefixes,
      label: "PROGRESSO",
      stroke: color_for_note_status.saturate(90%).darken(5%),
      it,
    )
  }

  let done_note = (
    prefixes: none,
    it,
  ) => {
    let color_for_note_status = oklch(85.66%, 0.082, 235.93deg)
    create_note_for_status(
      fill: color_for_note_status,
      prefixes: prefixes,
      label: "FEITO",
      stroke: color_for_note_status.saturate(75%),
      it,
    )
  }

  let open_discussion_note = (
    prefixes: none,
    it,
  ) => {
    let color_for_note_status = oklch(78.14%, 0.117, 248.13deg)
    create_note_for_status(
      fill: color_for_note_status,
      prefixes: prefixes,
      label: "ABERTO",
      stroke: color_for_note_status.saturate(75%),
      it,
    )
  }

  let closed_discussion_note = (
    prefixes: none,
    it,
  ) => {
    let color_for_note_status = oklch(78.14%, 0.05, 248.13deg)
    create_note_for_status(
      fill: color_for_note_status,
      prefixes: prefixes,
      label: "FECHADO",
      stroke: color_for_note_status.saturate(25%),
      it,
    )
  }

  (
    closed_discussion_note: closed_discussion_note,
    create_note_for_status: create_note_for_status,
    done_note: done_note,
    editorial_note: editorial_note,
    open_discussion_note: open_discussion_note,
    progress_note: progress_note,
    todo_note: todo_note,
  )
}
