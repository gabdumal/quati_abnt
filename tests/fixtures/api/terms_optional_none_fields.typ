// Optional term forms set to `none` are treated as omitted, so fallbacks work.

#import "../../../src/common/components/terms.typ": term_from_list

#term_from_list(
  entries: ((key: "term", short: [Term], plural: none, long: none),),
  key: "term",
  plural: true,
)
