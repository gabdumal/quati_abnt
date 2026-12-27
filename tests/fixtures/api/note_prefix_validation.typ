// Regression coverage for note-prefix validation returning none rather than an array.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

// Omitted prefixes must validate without contributing an empty array to the note output.
#quati-abnt.note.editor_note[An editor note without prefixes.]

// A supplied prefix array must also be validation-only and preserve the note content.
#quati-abnt.note.editor_note(
  prefixes: (
    (body: [REVISAR]),
    (body: [GABRIEL], fill: yellow),
  ),
)[An editor note with two prefixes.]

// Status-note composition appends its own prefix after validating caller prefixes.
#quati-abnt.note.todo_note(
  prefixes: ((body: [DOCUMENTAÇÃO]),),
)[A status note with a caller-supplied prefix.]
