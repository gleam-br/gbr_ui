//// Canonical Lustre & Tailwind bucket-sorting contract tests.

import gleam/string
import gleeunit/should
import lustre/element

import gbr/ui/lustre
import gbr/ui/theme

pub fn sort_tailwind_classes_separates_text_size_from_text_color_test() {
  let tokens = [
    lustre.Class("text-sm hover:bg-brand-600"),
    lustre.Class("w-full flex px-4"),
    lustre.Class("bg-surface"),
    lustre.Class("text-ink absolute"),
  ]

  lustre.sort_tailwind_classes(tokens)
  |> should.equal(
    "flex absolute w-full px-4 text-sm bg-surface text-ink hover:bg-brand-600",
  )
}

pub fn sort_tailwind_classes_unifies_class_and_conditional_classes_test() {
  let tokens = [
    lustre.Class("flex bg-surface"),
    lustre.Classes([
      #("p-4 bg-surface", True),
      #("hidden", False),
      #("text-ink", True),
    ]),
  ]

  lustre.sort_tailwind_classes(tokens)
  |> should.equal("flex p-4 bg-surface text-ink")
}

pub fn to_lustre_omits_empty_class_attribute_test() {
  let html =
    lustre.div(theme.new(), [], [lustre.text("plain")])
    |> element.to_string()

  string.contains(html, "class=") |> should.be_false()
}
