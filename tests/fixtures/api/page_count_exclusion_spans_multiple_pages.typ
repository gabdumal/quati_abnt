#import "../../../src/academic_work/components/page.typ": (exclude_content_from_page_count, first_page_number_state)

#set page(
  width: 12cm,
  height: 8cm,
  margin: 0.5cm,
  numbering: "1",
  number-align: top + end,
)

#first_page_number_state.update(7)
#counter(page).update(7)

Counted introductory page.

#pagebreak()
#metadata("excluded span starts here") <excluded-span-start>
#exclude_content_from_page_count(lorem(250))
#metadata("excluded span ends here") <excluded-span-end>
#pagebreak()

#context {
  let first_excluded_page = query(<excluded-span-start>).first().location().page()
  let last_excluded_page = query(<excluded-span-end>).first().location().page()
  let excluded_page_count = last_excluded_page - first_excluded_page + 1
  let expected_logical_page = 7 + here().page() - excluded_page_count - 1

  assert(excluded_page_count > 1)
  assert(counter(page).get().first() == expected_logical_page)

  [The logical page number after the excluded span is #counter(page).display("1").]
}
