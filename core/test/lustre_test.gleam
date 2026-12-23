//// Canonical Lustre & O(1) Tailwind merge contract + performance tests.

import gleam/float
import gleam/int
import gleam/string
import gleam/time/duration
import gleam/time/timestamp

import gleeunit/should
import lustre/element

import gbr/ui/lustre
import gbr/ui/theme

fn now_nanoseconds() {
  timestamp.system_time()
}

fn now_diff(diff) {
  timestamp.difference(diff, timestamp.system_time())
  |> duration.to_milliseconds
}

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

pub fn tailwind_merge_resolves_conflicts_and_shorthands_test() {
  lustre.sort_tailwind_classes([lustre.Class("px-3.5 py-2 p-0")])
  |> should.equal("p-0")

  lustre.sort_tailwind_classes([lustre.Class("p-4 pl-10")])
  |> should.equal("p-4 pl-10")

  lustre.sort_tailwind_classes([lustre.Class("bg-surface bg-brand-600")])
  |> should.equal("bg-brand-600")

  lustre.sort_tailwind_classes([lustre.Class("text-7xl text-ink")])
  |> should.equal("text-7xl text-ink")

  lustre.sort_tailwind_classes([lustre.Class("text-sm text-8xl")])
  |> should.equal("text-8xl")

  lustre.sort_tailwind_classes([
    lustre.Class("hover:bg-brand-600 hover:bg-action-700 bg-surface"),
  ])
  |> should.equal("bg-surface hover:bg-action-700")

  lustre.sort_tailwind_classes([lustre.Class("flex-row flex-col")])
  |> should.equal("flex-col")
}

pub fn to_lustre_omits_empty_class_attribute_test() {
  let html =
    lustre.div(theme.new(), [], [lustre.text("plain")])
    |> element.to_string()

  string.contains(html, "class=") |> should.be_false()
}

pub fn tailwind_merge_o1_per_token_performance_test() {
  let tokens_12 = [
    lustre.Class(
      "inline-flex items-center justify-center w-full px-4 py-2 "
      <> "text-sm font-semibold bg-surface text-ink border hover:bg-brand-600",
    ),
  ]
  let tokens_24 = [
    lustre.Class(
      "inline-flex items-center justify-center w-full px-4 py-2 "
      <> "text-sm font-semibold bg-surface text-ink border hover:bg-brand-600 "
      <> "flex flex-col gap-2 min-h-11 rounded-btn shadow-xs p-0 "
      <> "text-7xl text-brand-ink bg-action-700 hover:bg-action-600 opacity-90",
    ),
  ]

  // Warm-up JIT before timing
  run_merges(100, tokens_12)
  run_merges(100, tokens_24)

  let start_12 = now_nanoseconds()
  let Nil = run_merges(1000, tokens_12)
  let elapsed_12 = now_diff(start_12)
  let start_24 = now_nanoseconds()
  let Nil = run_merges(1000, tokens_24)
  let elapsed_24 = now_diff(start_24)

  let max_elapsed = 600
  let max_ratio = 1.0

  let denom = case elapsed_12 < max_elapsed {
    True -> max_elapsed
    False -> elapsed_12
  }
  let ratio = int.to_float(elapsed_24) /. int.to_float(denom)
  let assertfx = fn(clause, msg) {
    case clause {
      True -> should.be_true(True)
      False -> {
        echo msg
        should.be_true(False)
      }
    }
  }
  assertfx(
    { elapsed_24 < max_elapsed },
    string.inspect(elapsed_24) <> " < " <> int.to_string(max_elapsed),
  )
  assertfx(
    { ratio <. max_ratio },
    string.inspect(ratio) <> " < " <> float.to_string(max_ratio),
  )
}

fn run_merges(remaining: Int, tokens: List(lustre.UILustre)) -> Nil {
  case remaining <= 0 {
    True -> Nil
    False -> {
      let _ = lustre.sort_tailwind_classes(tokens)
      run_merges(remaining - 1, tokens)
    }
  }
}
