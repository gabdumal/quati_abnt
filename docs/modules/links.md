# Links module

The `links` module applies consistent text-color formatting to hyperlinks,
citations, cross-references, and footnote call and return markers. The module
can be used independently of the `article` and `academic_work` profiles.

## Public API

The module exposes `configure` as its document-level entry point and also
provides the `style` namespace containing its default values. `configure` accepts
the optional named parameter `color_of_links`, which defaults to
`style.color_of_links`. The default is defined in `src/links/style.typ`; supplying
a different value overrides it for hyperlinks, non-full-form citations,
references, footnote call markers, and the return links in footnote entries.
The call marker is a hyperlink nested inside its superscript, so the `links`
module styles it through the `link` element. The `footnotes` module controls
marker size and layout but does not assign link color.

`configure` returns a document transformation, so use it directly as a show rule:

```typst
#show: quati-abnt.links.configure()
```

This uses `quati-abnt.links.style.color_of_links`. To override it, pass a named
value explicitly:

```typst
#show: quati-abnt.links.configure(color_of_links: blue)
```

There is no separately exported `template` function. Omitting
`color_of_links` uses `quati-abnt.links.style.color_of_links`.

## Standalone examples

The examples in `tests/modules/links/` are compiled individually by
`scripts/test.py`. The generated PDFs are inspected for external link
annotations; review them visually to confirm the shared style default and an
explicit color override across hyperlinks, references, citations, and footnote
markers.
Cross-module compositions are covered by
`tests/modules/footnotes/links_compatibility.typ` and
`tests/modules/bibliography/links_compatibility.typ`; both configure links before
the collaborating module. The footnote slide fixture reverses that order and
uses a contrasting color. Both compositions check that call and return markers
inherit the configured link color regardless of declaration order.
