// Optional term forms set to `none` are treated as omitted, so fallbacks work.
#import "../../../src/common/components/terms.typ": get_term_in_list

#get_term_in_list(
  terms_entries: ((key: "term", short: [Term], plural: none, long: none),),
  term_key: "term",
  plural: true,
)
