//// Unit tests for `gbr_ui_storybook` v2.0 (typed args & white-label views).

import gleam/dynamic
import gleam/option.{None}
import gleam/string
import gleeunit
import gleeunit/should
import lustre/element

import gbr/ui/lustre as ui
import gbr/ui/storybook/args
import gbr/ui/storybook/decorator

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn args_fallback_decoders_test() {
  let empty = dynamic.nil()
  args.text(empty, "label", "fallback") |> should.equal("fallback")
  args.bool(empty, "open", True) |> should.be_true()
  args.int(empty, "count", 42) |> should.equal(42)
  args.float(empty, "ratio", 1.5) |> should.equal(1.5)
  args.optional_text(empty, "sub") |> should.equal(None)
  args.enum(empty, "tone", "neutral", [#("ok", "success")])
  |> should.equal("neutral")
}

pub fn decorator_split_light_dark_renders_both_surfaces_test() {
  let html =
    decorator.split_light_dark(fn() { ui.text("Preview") })
    |> element.to_string()

  string.contains(html, "data-theme=\"light\"") |> should.be_true()
  string.contains(html, "data-theme=\"dark\"") |> should.be_true()
  string.contains(html, "bg-canvas") |> should.be_true()
  string.contains(html, "Preview") |> should.be_true()
}
