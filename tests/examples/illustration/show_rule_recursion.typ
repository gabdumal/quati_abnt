// Verify that the original figures keep one counter/outline entry while the wrapper preserves width and footers.
#import "../../../src/common/components/illustration.typ": illustration

#set page(paper: "a4", margin: 2cm)
#set text(font: "Liberation Serif", size: 12pt)

= Figure footer show-rule recursion

#illustration(width: 6cm, source: [First custom source.])[
  #figure(
    rect(width: 100%, height: 2cm, fill: blue),
    caption: [First figure],
  ) <first-figure>

  #figure(
    rect(width: 100%, height: 2cm, fill: red),
    caption: [Second figure],
  ) <second-figure>
]

#illustration(width: 6cm, source: none, note: [A note without a source.])[
  #figure(
    rect(width: 100%, height: 2cm, fill: green),
    caption: [Figure with a note but no source],
  ) <figure-without-source>
]

// Place must float the complete illustration, including its footer.
#place(
  auto,
  float: true,
)[
  #illustration(width: 6cm, source: [A floating source.])[
    #figure(
      rect(width: 100%, height: 2cm, fill: orange),
      caption: [Positioned figure with its footer],
    ) <positioned-figure>
  ]
]

// A nested block with relative width must resolve against the illustration width.
#illustration(width: 3cm, source: none)[
  #figure(
    block(width: 100%, stroke: blue)[
      #rect(width: 100%, height: 2cm, fill: purple)
    ],
    caption: [Nested block respects the illustration width],
  ) <nested-block-figure>
]

References must remain attached to the original figures: @first-figure, @second-figure, @figure-without-source, @positioned-figure, and @nested-block-figure.

= Figure outline regression check

#outline(target: figure)
