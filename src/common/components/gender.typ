// # Gender. Gênero.

#import "validation.typ": require_boolean, require_one_of

#let ending_for_gender(
  gender: none,
  masculine_final_vowel: true,
  plural: false,
) = {
  require_one_of(gender, "gender", ("m", "f"))
  require_boolean(masculine_final_vowel, "masculine_final_vowel")
  require_boolean(plural, "plural")

  if gender == "m" {
    if masculine_final_vowel {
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
