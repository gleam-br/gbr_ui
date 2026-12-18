//// GBR: UI PDV Atoms — Primitivas atomicas headful white-label sobre
//// `gbr_ui/core` + `gbr/ui/pdv/recipe`.

import gleam/option.{type Option, None, Some}

import lustre/attribute.{type Attribute} as attr
import lustre/element.{type Element, text}
import lustre/event

import gbr/ui/lustre as ui
import gbr/ui/lustre/button as core_button
import gbr/ui/lustre/divider as core_divider
import gbr/ui/lustre/indicator as core_indicator
import gbr/ui/lustre/input as core_input
import gbr/ui/lustre/svg/lucide
import gbr/ui/lustre/typo
import gbr/ui/pdv/recipe
import gbr/ui/pdv/status.{type StatusTone}
import gbr/ui/theme.{type UIAppearance, type UISize, type UIVariant}

/// Botao tatil CVA (atributo `disabled` derivado automaticamente de `UIState`).
pub fn btn(
  variant: UIVariant,
  appearance: UIAppearance,
  size: UISize,
  disabled: Bool,
  attrs: List(Attribute(msg)),
  children: List(Element(msg)),
) -> Element(msg) {
  let state = case disabled {
    True -> theme.StateDisabled
    False -> theme.StateIdle
  }
  core_button.normal()
  |> core_button.with_theme(fn(_) {
    recipe.button_theme(variant, appearance, size, state)
  })
  |> core_button.view(attrs, children)
}

/// Chip interativo com `aria-pressed` para filtros e seletores segmentados.
pub fn chip(
  active: Bool,
  variant: UIVariant,
  attrs: List(Attribute(msg)),
  children: List(Element(msg)),
) -> Element(msg) {
  let pressed = case active {
    True -> "true"
    False -> "false"
  }
  core_button.normal()
  |> core_button.with_theme(fn(_) { recipe.chip_theme(active, variant) })
  |> core_button.view(
    [attr.attribute("aria-pressed", pressed), ..attrs],
    children,
  )
}

/// Etiqueta semantica (`badge`) tabular.
pub fn badge(
  variant: UIVariant,
  appearance: UIAppearance,
  label: String,
) -> Element(msg) {
  ui.span(recipe.badge_theme(variant, appearance), [], [text(label)])
}

/// Ponto indicador de status operacional sobre `--gbr-status-*`.
pub fn status_dot(tone: StatusTone, pulse: Bool) -> Element(msg) {
  core_indicator.new()
  |> core_indicator.with_theme(fn(_) { recipe.status_dot_theme(tone, pulse) })
  |> core_indicator.view([])
}

/// Divisor horizontal semantico.
pub fn hr() -> Element(msg) {
  let div_recipe = ui.recipe_class("border-0 border-t border-border")
  core_divider.new()
  |> core_divider.with_recipe(div_recipe)
  |> core_divider.view([])
}

/// Campo de texto rotulado com erro de validacao acessivel.
pub fn text_field(
  id: String,
  label: String,
  val: String,
  placeholder: String,
  err: Option(String),
  on_val: fn(String) -> msg,
) -> Element(msg) {
  labeled_input(id, label, core_input.text(id), val, placeholder, err, on_val)
}

/// Campo numerico/PIN mascarado rotulado.
pub fn pin_field(
  id: String,
  label: String,
  val: String,
  placeholder: String,
  err: Option(String),
  on_val: fn(String) -> msg,
) -> Element(msg) {
  labeled_input(
    id,
    label,
    core_input.password(id),
    val,
    placeholder,
    err,
    on_val,
  )
}

/// Campo de busca com icone lupa e botao limpar inline.
pub fn search_field(
  id: String,
  val: String,
  placeholder: String,
  on_val: fn(String) -> msg,
) -> Element(msg) {
  ui.div(ui.styled("relative flex-1"), [], [
    ui.span(
      ui.styled(
        "pointer-events-none absolute left-3 top-1/2 -translate-y-1/2 "
        <> "text-ink-muted",
      ),
      [],
      [lucide.search(18)],
    ),
    core_input.text(id)
      |> core_input.with_value(val)
      |> core_input.with_theme(fn(_) {
        recipe.input_theme(False, theme.SizeMd)
        |> theme.append_base([ui.Class("pl-10 pr-10")])
      })
      |> core_input.view([
        attr.placeholder(placeholder),
        attr.attribute("aria-label", placeholder),
        event.on_input(on_val),
      ]),
    search_clear_btn(val, on_val),
  ])
}

// --- Internal ---------------------------------------------------------------

fn search_clear_btn(val: String, on_val: fn(String) -> msg) -> Element(msg) {
  case val == "" {
    True -> element.none()
    False ->
      core_button.normal()
      |> core_button.with_theme(fn(_) {
        ui.styled(
          "absolute right-2 top-1/2 -translate-y-1/2 inline-flex size-8 "
          <> "items-center justify-center rounded-full text-ink-muted "
          <> "hover:bg-surface-subtle hover:text-ink cursor-pointer",
        )
      })
      |> core_button.view(
        [
          attr.attribute("aria-label", "Limpar busca"),
          event.on_click(on_val("")),
        ],
        [lucide.close(16)],
      )
  }
}

fn labeled_input(
  id: String,
  label: String,
  base: core_input.Model,
  val: String,
  placeholder: String,
  err: Option(String),
  on_val: fn(String) -> msg,
) -> Element(msg) {
  let has_err = option.is_some(err)
  let err_id = id <> "-err"
  let aria_attrs = error_aria_attrs(has_err, err_id)
  let label_recipe = ui.recipe_class("text-xs font-semibold text-ink-muted")
  ui.div(ui.styled("flex flex-col gap-1"), [], [
    typo.new(typo.Label(theme.SizeXs))
      |> typo.with_recipe(label_recipe)
      |> typo.view_text(label, [attr.for(id)]),
    base
      |> core_input.with_value(val)
      |> core_input.with_theme(fn(_) {
        recipe.input_theme(has_err, theme.SizeMd)
      })
      |> core_input.view([
        attr.placeholder(placeholder),
        event.on_input(on_val),
        ..aria_attrs
      ]),
    render_field_error(err, err_id),
  ])
}

fn error_aria_attrs(has_err: Bool, err_id: String) -> List(Attribute(msg)) {
  case has_err {
    True -> [
      attr.attribute("aria-invalid", "true"),
      attr.attribute("aria-describedby", err_id),
    ]
    False -> []
  }
}

fn render_field_error(err: Option(String), err_id: String) -> Element(msg) {
  case err {
    None -> element.none()
    Some(msg) ->
      ui.span(
        ui.styled("text-xs font-medium text-danger-ink"),
        [attr.id(err_id)],
        [text(msg)],
      )
  }
}
