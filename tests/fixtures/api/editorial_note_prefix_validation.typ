// # Editorial Note Prefix Validation. Validação de prefixos de notas editoriais.
// Regression coverage for editorial-note prefix validation returning none rather than an array.

#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let (editorial_note, todo_note) = quati-abnt.editorial_notes.configure()

// Omitted prefixes must validate without contributing an empty array to the note output.
#editorial_note[An editor note without prefixes.]

// A supplied prefix array must also be validation-only and preserve the note content.
#editorial_note(
  prefixes: (
    (body: [REVISAR]),
    (body: [GABRIEL], fill: yellow),
  ),
)[An editor note with two prefixes.]

// Status-note composition appends its own prefix after validating caller prefixes.
#todo_note(
  prefixes: ((body: [DOCUMENTAÇÃO]),),
)[A status note with a caller-supplied prefix.]

// A prefix stroke inherits every omitted property from the outer stroke.
#editorial_note(
  stroke: (paint: navy, thickness: 2pt, cap: "round"),
  prefixes: ((body: [PARECER], stroke: (paint: teal)),),
)[A prefix may override only the outer stroke color.]
