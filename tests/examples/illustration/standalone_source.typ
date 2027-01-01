// Exercise the low-level illustration component without configuring a profile.
#import "../../../src/common/components/illustration.typ": footer_of_illustration, illustration

#set page(paper: "a4", margin: 2cm)
#set text(font: "Liberation Serif", size: 12pt)

= Standalone illustration source

// The component resolves its own default `source: auto` without document metadata.
#illustration(width: 5cm)[
  #figure(
    rect(width: 100%, height: 2cm, fill: blue),
    caption: [Default source],
  )
]

// Explicit `auto` has the same standalone behavior.
#illustration(width: 5cm, source: auto)[
  #figure(
    rect(width: 100%, height: 2cm, fill: red),
    caption: [Explicit automatic source],
  )
]

// `none` suppresses the source but does not suppress notes.
#illustration(width: 5cm, source: none, note: [A note without a source.])[
  #figure(
    rect(width: 100%, height: 2cm, fill: green),
    caption: [No source],
  )
]

// The footer is independently usable and resolves `auto` on its own.
#footer_of_illustration()

#footer_of_illustration(source: none)

#footer_of_illustration(source: [a custom source.])
