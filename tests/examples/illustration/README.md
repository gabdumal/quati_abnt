# Illustration examples

- `standalone_source.typ` demonstrates the low-level source defaults without a configured template.
- `show_rule_recursion.typ` demonstrates multiple figures with source/note footers in one illustration scope, including an explicit `source: none` case, references, a figure outline, a `place` wrapper around the complete composition, and nested blocks with relative widths.

Compile either example manually from the repository root, for example:

```bash
typst compile --root . tests/examples/illustration/show_rule_recursion.typ .build/show_rule_recursion.pdf
```
