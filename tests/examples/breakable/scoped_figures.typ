// Illustrate that breakable pagination is opt-in and scoped to its body.
#import "../../../src/common/components/breakable.typ": breakable
#import "../../../src/common/components/illustration.typ": illustration

#set page(paper: "a5", margin: 1.5cm)
#set text(font: "Liberation Serif", size: 10pt)
#set figure.caption(position: top)

= Breakable illustration

#lorem(220)

#breakable[
  #illustration(
    width: 100%,
    source: [A source that follows the final fragment.],
    note: [An explanatory note that follows the source.],
  )[
    #figure(
      text()[#lorem(250)],
      caption: [A long text illustration],
      kind: "text",
      supplement: "Texto",
    ) <long-text-figure>
  ]
]

#lorem(270)

= Regular illustrations inside breakable illustration

#breakable[
  #illustration(
    width: 100%,
    source: [A source that follows the final fragment.],
    note: [An explanatory note that follows the source.],
  )[
    #figure(
      rect(width: 100%, height: 2cm, fill: blue),
      caption: [A regular indivisible figure],
    )
  ]
]

#lorem(340)

#breakable[
  #illustration(
    width: 100%,
    source: [A source that follows the final fragment.],
    note: [An explanatory note that follows the source.],
  )[
    #figure(
      rect(width: 100%, height: 2cm, fill: blue),
      caption: [A regular indivisible figure],
    )
  ]
]

#lorem(340)

= Regular illustration outside the breakable scope

#illustration(width: 70%)[
  #figure(
    rect(width: 100%, height: 2cm, fill: blue),
    caption: [A regular indivisible figure],
  ) <regular-figure>
]

References: @long-text-figure and @regular-figure.
