#import "../../packages.typ": *
#import "../../components.typ": *


= Introdução <seção:introdução>

Esta é a @seção:introdução, de introdução.

== Citação

#cite_in_prose(
  <dumont:1918:o_que_eu_vi_o_que_nós_veremos>,
  supplement: "p. 15",
) disse: "Quero um balão de cem metros cúbicos".

#quote(
  attribution: [
    #cite(
      <dumont:1918:o_que_eu_vi_o_que_nós_veremos>,
      supplement: "p. 15",
    ).
  ],
  block: true,
)[
  --- Quero um balão de cem metros cúbicos.

  Grande espanto!
  Creio mesmo que pensaram que eu era doido.
  Alguns meses depois, o "Brasil", com grande espanto de todos os entendidos, atravessava Paris, lindo na sua transparência, como uma grande bola de sabão
]

== Ilustração

#format_figure(
  sticky: true,
  [
    #figure(
      caption: [
        Retângulo preto
      ],
      image(
        height: 2cm,
        width: 5.25cm,
        "../../assets/images/black_square.png",
      ),
    )<figura:retângulo_preto>
  ],
)

Esta é a @figura:retângulo_preto.

== Nota de rodapé

Exemplo de nota de rodapé
#footnote[
  Este é o texto da nota de rodapé.
].

== Nota de editor

#note_from_alice()[
  Nota da Alice.
]

#note_from_gabriel(note: todo_note)[
  Nota de afazeres do Gabriel.
]

== Texto mono-espaçado

```
Lorem ipsum dolor sit amet, consectetur adipiscing elit,
sed do eiusmod tempor incididunt ut labore et dolore magnam
aliquam quaerat voluptatem.
```

== Equações

#format_figure(
  // placement: auto,
)[
  #figure(
    supplement: "Esquema",
    kind: "scheme",
    caption: [
      Soma entre dois números.
    ],
  )[
    #equation(
      width: 41.82%,
    )[
      $ 1 + 1 = 2 $ <equação:soma>
    ]
  ]
]

== Glossário

Exemplo de uso de texto no glossário:
@rn.

Exemplo de uso de termo útil: #term("software").

= Fundamentação teórica <seção:fundamentação>

= Material e métodos <seção:métodos>

= Resultados <seção:resultados>

#lorem(50)

= Considerações finais <seção:considerações>

#lorem(20)

#lorem(20)
