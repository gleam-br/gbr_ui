import gleam/option.{Some}
import gleeunit
import gleeunit/should

import gbr/ui/app/context
import gbr/ui/app/darkmode
import gbr/ui/lustre
import gbr/ui/lustre/box
import gbr/ui/lustre/divider
import gbr/ui/lustre/header
import gbr/ui/lustre/indicator
import gbr/ui/lustre/modal
import gbr/ui/theme

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn theme_paint_test() {
  let t =
    theme.new()
    |> theme.with_variant(theme.VariantPrimary)
    |> theme.with_appearance(theme.AppearanceFilled)
    |> theme.with_state(theme.StateIdle)
    |> theme.with_base_to_tokens(fn() { ["base-class"] })
    |> theme.with_design_to_tokens(fn(v, a, s) {
      case v, a, s {
        theme.VariantPrimary, theme.AppearanceFilled, theme.StateIdle -> [
          "bg-primary-500", "text-white",
        ]
        _, _, _ -> ["bg-gray-500"]
      }
    })

  let tokens = theme.paint(t)

  tokens
  |> should.equal(["base-class", "bg-primary-500", "text-white"])
}

pub fn theme_fallback_test() {
  let t =
    theme.new()
    |> theme.with_variant(theme.VariantSecondary)
    |> theme.with_appearance(theme.AppearanceFilled)
    |> theme.with_state(theme.StateIdle)
    |> theme.with_design_to_tokens(fn(v, a, s) {
      case v, a, s {
        theme.VariantPrimary, theme.AppearanceFilled, theme.StateIdle -> [
          "bg-primary-500",
        ]
        _, _, _ -> ["bg-gray-500"]
      }
    })

  let tokens = theme.paint(t)

  tokens
  |> should.equal(["bg-gray-500"])
}

pub fn darkmode_toggle_and_roundtrip_test() {
  let sys = darkmode.new()
  darkmode.is_dark(sys, True) |> should.be_true
  darkmode.is_dark(sys, False) |> should.be_false

  let toggled = darkmode.toggle(sys, False)
  darkmode.is_dark(toggled, False) |> should.be_true
  darkmode.to_string(darkmode.preference(toggled)) |> should.equal("dark")

  let back = darkmode.toggle(toggled, False)
  darkmode.is_dark(back, True) |> should.be_false
  darkmode.to_string(darkmode.preference(back)) |> should.equal("light")

  darkmode.from_string("dark")
  |> darkmode.to_string
  |> should.equal("dark")
}

pub fn context_darkmode_and_headless_themes_test() {
  let ctx = context.default() |> context.with_darkmode(darkmode.from_bool(True))
  let assert Some(dm) = context.darkmode(ctx)
  darkmode.is_dark(dm, False) |> should.be_true

  let _ =
    box.new()
    |> box.with_theme_stacking(theme.StackModal)
    |> box.view([], [])
  let _ =
    header.new()
    |> header.with_theme(fn(t) { t })
    |> header.with_theme_wrapper(fn(t) { t })
    |> header.render
    |> header.view([], [], [])
  let _ =
    modal.new()
    |> modal.with_theme(fn(t) { t })
    |> modal.with_open(True)
    |> modal.view([], [])
  let _ =
    divider.new()
    |> divider.with_theme(fn(t) { t })
    |> divider.view([])
  let _ =
    indicator.new()
    |> indicator.with_theme(fn(t) { t })
    |> indicator.with_design(fn(_, _, _) { [lustre.Class("bg-emerald-500")] })
    |> indicator.view
  Nil
}
