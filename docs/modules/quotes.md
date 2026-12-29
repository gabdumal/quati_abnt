# Quotes module

The `quotes` module formats inline and block quotations. The academic-work
epigraph component reuses the same formatter.

Apply it with:

```typst
#show: quati-abnt.quotes.configure()
```

Use `#quote[...]` for an inline quotation and `#quote(block: true)[...]` for a
long quotation. The author must choose the block form; the module does not
infer the quotation length from the rendered line count. Attribution and source
information remain the document author's responsibility.
