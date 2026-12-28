# Editorial Notes Module. Módulo de notas editoriais

This directory contains standalone example documents and regression tests for
the `editorial_notes` module. Each Typst file is compiled individually by
`scripts/test.py`, without relying on either document profile.

The module exports only `configure`. Each example destructures the returned
constructor dictionary using Typst's `let` destructuring syntax.

| File | Behavior under test |
| --- | --- |
| `defaults.typ` | Inherits font family, font size, and paragraph formatting from the surrounding context. |
| `font_family.typ` | Independently overrides only the note font family while retaining contextual font size and paragraph properties. |
| `visibility.typ` | `display: false` hides notes while preserving ordinary content and visible notes from another configured instance. |
| `composition.typ` | Prefixes, status notes, author-style wrappers, and nested notes remain composable. |

Invalid configuration fixtures live in `tests/fixtures/invalid_api/` and are
compiled as expected failures by the main test runner.
