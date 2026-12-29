# Footnotes module

The `footnotes` module formats native Typst footnotes as explanatory notes at
the bottom of the page. Apply it with:

```typst
#show: quati-abnt.footnotes.configure()
```

Notes are numbered continuously through the document. Restarting numbering at
headings is unsupported. The module does not provide reference notes, margin
notes, or endnotes. The article profile's author annotations are a separate
prefatory sequence, not a footnote-restart feature.

For colored call and return links, configure `links` before `footnotes`. This
order is currently significant for the call marker.
