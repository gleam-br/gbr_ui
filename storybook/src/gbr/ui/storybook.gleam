//// GBR: UI Storybook Module v2.0 (zero panic, typed controls & decorators).

import gleam/dynamic.{type Dynamic}
import gleam/string

import lustre
import lustre/element.{type Element}

/// Renderiza um componente Lustre no canvas do Storybook sem `panic`.
pub fn render(
  view: fn(Dynamic) -> Element(any_msg),
) -> fn(Dynamic, Dynamic) -> Dynamic {
  let renderer = ffi_do_render(mount)
  fn(args, context) { renderer(args, context, view) }
}

type Render(args, context, view, out) =
  fn(args, context, view) -> out

@external(javascript, "../../internal/storybook_ffi.mjs", "do_render")
fn ffi_do_render(
  mount: fn(
    String,
    Dynamic,
    fn(Dynamic) -> Element(any_msg),
    fn(String) -> Nil,
    fn(String) -> Nil,
  ) -> Nil,
) -> Render(Dynamic, Dynamic, fn(Dynamic) -> Element(any_msg), Dynamic)

fn mount(
  selector: String,
  args: Dynamic,
  story_view: fn(Dynamic) -> Element(any_msg),
  on_action: fn(String) -> Nil,
  on_error: fn(String) -> Nil,
) -> Nil {
  let app =
    lustre.simple(
      init: fn(_) { Nil },
      update: fn(_model, msg_str) {
        on_action(msg_str)
        Nil
      },
      view: fn(_model) {
        story_view(args)
        |> element.map(string.inspect)
      },
    )

  case lustre.start(app, selector, Nil) {
    Ok(_) -> Nil
    Error(err) -> on_error(string.inspect(err))
  }
}
