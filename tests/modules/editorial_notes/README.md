# Editorial Notes Module. Módulo de notas editoriais

This directory contains standalone output examples for the `editorial_notes`
module. Each Typst file is compiled individually by `scripts/test.py`, without
relying on either document profile. The generated PDFs are inspected for visible
content, suppression behavior, and embedded font-family names.

The module exports only `configure`. Each example destructures the returned
constructor dictionary using Typst's `let` destructuring syntax.

| File | Rendered behavior inspected |
| --- | --- |
| `defaults.typ` | Inherits font family, font size, and paragraph formatting from the surrounding context. |
| `font_family.typ` | Independently overrides only the note font family while retaining contextual font size and paragraph properties. |
| `visibility.typ` | `display: false` hides notes while preserving ordinary content and visible notes from another configured instance. |
| `composition.typ` | Prefixes, status notes, author-style wrappers, and nested notes remain composable. |

Invalid configuration examples live in `tests/fixtures/invalid_api/`; their
compiler diagnostics are retained and inspected as text artifacts by the main
runner. Source syntax and implementation conventions are reviewed separately.
