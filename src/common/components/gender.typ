// # Gender. Gênero.

#import "validation.typ": require_boolean, require_one_of

#let get_gender_ending(
  gender: none,
  masculine_ends_with_vowel: true,
  plural: false,
) = {
  require_one_of(gender, "gender", ("m", "f"))
  require_boolean(masculine_ends_with_vowel, "masculine_ends_with_vowel")
  require_boolean(plural, "plural")

  if gender == "m" {
    if masculine_ends_with_vowel {
      "o"
    } else {
      if plural {
        "e"
      }
    }
  } else if gender == "f" {
    "a"
  }
  if plural {
    "s"
  }
}
