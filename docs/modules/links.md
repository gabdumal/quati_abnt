# Links module

The `links` module applies a shared color to hyperlinks, citations,
cross-references, and footnote markers. It can be used independently of the
document profiles.

```typst
#show: quati-abnt.links.configure()
#show: quati-abnt.footnotes.configure()
```

Set `color_of_links` to override the default link color:

```typst
#show: quati-abnt.links.configure(color_of_links: blue)
```

Configure `links` before `footnotes` so the call marker receives the link
color. The declaration order is a current integration limitation.
