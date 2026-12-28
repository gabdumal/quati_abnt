# Links Module. Módulo de ligações.

The `links` module applies consistent text-color formatting to hyperlinks,
citations, cross-references, and footnote markers. It can be used independently
of the `article` and `academic_work` profiles.

## Public API

The module exports only `configure`. It accepts the optional named parameter
`color_of_links`, whose default is `none`. When omitted, the module does not override the existing text color or Typst's
default styling for any of those elements. When supplied, the configured color
applies to links, non-full-form citations, references, and footnote markers.

`configure` returns a document transformation, so use it directly as a show rule:

```typst
#show: quati-abnt.links.configure()
```

To override the color explicitly:

```typst
#show: quati-abnt.links.configure(color_of_links: blue)
```

There is no separately exported `template` function or default color constant.
Both document profiles use the inherited-color default.

## Standalone examples

The examples in `tests/modules/links/` are compiled individually by
`scripts/test.py`. They cover the inherited default and an explicit color
override across hyperlinks, references, citations, and footnotes.
