// A list entry is a dictionary with required key, short, and long fields.
// The validator must report the missing key using dictionary membership.
#import "../../../src/academic_work/pages/pre_textual/list_of_abbreviations.typ": include_list_of_abbreviations_page

#include_list_of_abbreviations_page(
  abbreviations_entries: ((
    short: [UFJF],
    long: [Universidade Federal de Juiz de Fora],
  ),),
)
