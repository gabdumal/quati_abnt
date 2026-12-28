# Links Module. Módulo de ligações

These documents exercise the public `links` API independently of either document
profile. The module exposes only `configure`, which returns a document
transformation suitable for direct use in a `show` rule.

| File | Behavior under test |
| --- | --- |
| `defaults.typ` | Links, citations, references, and footnotes leave the active context and Typst defaults unchanged when no override is supplied. |
| `color.typ` | One explicit color is applied to links, citations, references, and footnotes. |

Invalid colors are tested by `tests/fixtures/invalid_api/invalid_links_color.typ`.
