// Glossarium's `short` form is optional, and `custom` can hold arbitrary data.
// Optional `none` values are omitted before entries are forwarded to Glossarium.
#import "../../../src/common/components/glossary.typ": prepare_glossary_entries

#let prepared = prepare_glossary_entries(entries: (
  (key: "key_fallback"),
  (
    key: "custom_payload",
    short: none,
    long: none,
    group: none,
    custom: (unit: 1),
  ),
  (
    key: "with_short",
    short: [Term],
    description: none,
    group: "Examples",
  ),
))

#assert(prepared.len() == 3)
#assert("short" not in prepared.at(0))
#assert("long" not in prepared.at(1))
#assert("group" not in prepared.at(1))
#assert(prepared.at(1).custom.unit == 1)
#assert(prepared.at(2).group == "Examples")
