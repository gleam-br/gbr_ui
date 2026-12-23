//// GBR: UI PDV Control — Botoes, chips, kbd, stepper e campos (Builder API).

import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}

import lustre/attribute.{type Attribute} as attr
import lustre/element.{type Element, text}
import lustre/event

import gbr/ui/headless/button as core_button
import gbr/ui/headless/input as core_input
import gbr/ui/layout/divider as core_divider
import gbr/ui/lustre as ui
import gbr/ui/media/lucide
import gbr/ui/media/typo
import gbr/ui/pdv/density.{type Density, Comfortable, Compact}
import gbr/ui/pdv/i18n.{type PdvLabels}
import gbr/ui/pdv/recipe
import gbr/ui/theme.{type UIAppearance, type UISize, type UIVariant}

/// Dica visual de atalho de teclado (`<kbd>`), oculta em touch (`<md`)
/// e da arvore de acessibilidade (`aria-hidden="true"`).
pub fn kbd(key: String) -> Element(msg) {
  ui.kbd(recipe.kbd_theme(), [attr.attribute("aria-hidden", "true")], [
    text(key),
  ])
}

/// Divisor horizontal semantico.
pub fn hr() -> Element(msg) {
  let div_recipe = ui.recipe_class("border-0 border-t border-border")
  core_divider.new()
  |> core_divider.with_recipe(div_recipe)
  |> core_divider.view([])
}

/// Configuracao pipeavel de botao tatil CVA com atalho opcional `<kbd>`.
pub opaque type Button(msg) {
  Button(
    variant: UIVariant,
    appearance: UIAppearance,
    size: UISize,
    disabled: Bool,
    shortcut: Option(String),
    children: List(Element(msg)),
  )
}

/// Cria um botao com padroes seguros (`Default`, `Outline`, `SizeMd`).
pub fn button(children: List(Element(msg))) -> Button(msg) {
  Button(
    variant: theme.VariantDefault,
    appearance: theme.AppearanceOutline,
    size: theme.SizeMd,
    disabled: False,
    shortcut: None,
    children: children,
  )
}

pub fn variant(b: Button(msg), v: UIVariant) -> Button(msg) {
  Button(..b, variant: v)
}

pub fn appearance(b: Button(msg), a: UIAppearance) -> Button(msg) {
  Button(..b, appearance: a)
}

pub fn size(b: Button(msg), s: UISize) -> Button(msg) {
  Button(..b, size: s)
}

pub fn disabled(b: Button(msg), is_disabled: Bool) -> Button(msg) {
  Button(..b, disabled: is_disabled)
}

pub fn shortcut(b: Button(msg), key: String) -> Button(msg) {
  Button(..b, shortcut: Some(key))
}

/// Renderiza o botao tatil CVA (`disabled` derivado de `UIState`).
pub fn view_button(
  b: Button(msg),
  attrs: List(Attribute(msg)),
) -> Element(msg) {
  let state = case b.disabled {
    True -> theme.StateDisabled
    False -> theme.StateIdle
  }
  let #(btn_attrs, content) = case b.shortcut {
    None -> #(attrs, b.children)
    Some(key) -> #(
      [attr.attribute("aria-keyshortcuts", key), ..attrs],
      list.append(b.children, [kbd(key)]),
    )
  }
  core_button.normal()
  |> core_button.with_theme(fn(_) {
    recipe.button_theme(b.variant, b.appearance, b.size, state)
  })
  |> core_button.view(btn_attrs, content)
}

/// Configuracao pipeavel de chip interativo (`aria-pressed`).
pub opaque type Chip(msg) {
  Chip(active: Bool, variant: UIVariant, children: List(Element(msg)))
}

pub fn chip(active: Bool, children: List(Element(msg))) -> Chip(msg) {
  Chip(active: active, variant: theme.VariantSecondary, children: children)
}

pub fn chip_variant(c: Chip(msg), v: UIVariant) -> Chip(msg) {
  Chip(..c, variant: v)
}

pub fn view_chip(c: Chip(msg), attrs: List(Attribute(msg))) -> Element(msg) {
  let pressed = case c.active {
    True -> "true"
    False -> "false"
  }
  core_button.normal()
  |> core_button.with_theme(fn(_) { recipe.chip_theme(c.active, c.variant) })
  |> core_button.view(
    [attr.attribute("aria-pressed", pressed), ..attrs],
    c.children,
  )
}

/// Configuracao pipeavel de campo de entrada rotulado com erro acessivel.
pub opaque type Field(msg) {
  Field(
    id: String,
    label: String,
    base: core_input.Model,
    val: String,
    placeholder: String,
    err: Option(String),
    on_val: fn(String) -> msg,
  )
}

pub fn text_field(
  id: String,
  label: String,
  val: String,
  on_val: fn(String) -> msg,
) -> Field(msg) {
  Field(id, label, core_input.text(id), val, "", None, on_val)
}

pub fn pin_field(
  id: String,
  label: String,
  val: String,
  on_val: fn(String) -> msg,
) -> Field(msg) {
  Field(id, label, core_input.password(id), val, "", None, on_val)
}

pub fn with_placeholder(f: Field(msg), p: String) -> Field(msg) {
  Field(..f, placeholder: p)
}

pub fn with_error(f: Field(msg), err: Option(String)) -> Field(msg) {
  Field(..f, err: err)
}

pub fn view_field(f: Field(msg)) -> Element(msg) {
  let has_err = option.is_some(f.err)
  let err_id = f.id <> "-err"
  let desc = case has_err {
    True -> err_id
    False -> ""
  }
  let lbl_recipe = ui.recipe_class("text-xs font-semibold text-ink-muted")
  ui.div(ui.styled("flex flex-col gap-1"), [], [
    typo.new(typo.Label(theme.SizeXs))
      |> typo.with_recipe(lbl_recipe)
      |> typo.view_text(f.label, [attr.for(f.id)]),
    f.base
      |> core_input.with_value(f.val)
      |> core_input.with_invalid(has_err)
      |> core_input.with_described_by(desc)
      |> core_input.with_theme(fn(_) {
        recipe.input_theme(has_err, theme.SizeMd)
      })
      |> core_input.view([
        attr.placeholder(f.placeholder),
        event.on_input(f.on_val),
      ]),
    render_field_error(f.err, err_id),
  ])
}

/// Configuracao pipeavel de busca inline com lupa, `<kbd>` e botao limpar.
pub opaque type SearchField(msg) {
  SearchField(
    id: String,
    val: String,
    placeholder: String,
    shortcut: Option(String),
    clear_label: String,
    on_val: fn(String) -> msg,
  )
}

pub fn search_field(
  id: String,
  val: String,
  on_val: fn(String) -> msg,
) -> SearchField(msg) {
  let defaults = i18n.pt_br()
  SearchField(id, val, "", None, defaults.clear_search_aria, on_val)
}

pub fn with_search_placeholder(
  s: SearchField(msg),
  p: String,
) -> SearchField(msg) {
  SearchField(..s, placeholder: p)
}

pub fn with_search_shortcut(
  s: SearchField(msg),
  key: String,
) -> SearchField(msg) {
  SearchField(..s, shortcut: Some(key))
}

pub fn with_clear_label(s: SearchField(msg), lbl: String) -> SearchField(msg) {
  SearchField(..s, clear_label: lbl)
}

pub fn view_search(s: SearchField(msg)) -> Element(msg) {
  let icon_cls =
    "pointer-events-none absolute left-3 top-1/2 -translate-y-1/2 "
    <> "text-ink-muted"
  ui.div(ui.styled("relative flex-1"), [], [
    ui.span(ui.styled(icon_cls), [], [lucide.search(18)]),
    core_input.text(s.id)
      |> core_input.with_value(s.val)
      |> core_input.with_theme(fn(_) {
        recipe.input_theme(False, theme.SizeMd)
        |> theme.append_tokens([ui.Class("pl-10 pr-12")])
      })
      |> core_input.view([
        attr.placeholder(s.placeholder),
        attr.attribute("aria-label", s.placeholder),
        event.on_input(s.on_val),
      ]),
    search_right_slot(s),
  ])
}

/// Configuracao pipeavel do stepper `- / qtd / +` com i18n e densidade.
pub opaque type QtyStepper(msg) {
  QtyStepper(
    qty: Int,
    item_label: String,
    labels: PdvLabels,
    density: Density,
    on_decrement: msg,
    on_increment: msg,
  )
}

pub fn qty_stepper(
  qty: Int,
  item_label: String,
  on_decrement: msg,
  on_increment: msg,
) -> QtyStepper(msg) {
  QtyStepper(
    qty,
    item_label,
    i18n.pt_br(),
    Comfortable,
    on_decrement,
    on_increment,
  )
}

pub fn with_stepper_labels(
  s: QtyStepper(msg),
  labels: PdvLabels,
) -> QtyStepper(msg) {
  QtyStepper(..s, labels: labels)
}

pub fn with_stepper_density(s: QtyStepper(msg), d: Density) -> QtyStepper(msg) {
  QtyStepper(..s, density: d)
}

pub fn view_stepper(s: QtyStepper(msg)) -> Element(msg) {
  let #(gap_cls, w_cls, icon_sz) = case s.density {
    Comfortable -> #("gap-1.5", "w-6 text-xs", 13)
    Compact -> #("gap-1", "w-5 text-[11px]", 12)
  }
  let dec_lbl = s.labels.decrement_prefix <> " " <> s.item_label
  let inc_lbl = s.labels.increment_prefix <> " " <> s.item_label
  let dec_btn =
    button([lucide.minus(icon_sz)])
    |> size(theme.SizeXs)
    |> view_button([
      attr.attribute("aria-label", dec_lbl),
      event.on_click(s.on_decrement),
    ])
  let inc_btn =
    button([lucide.plus(icon_sz)])
    |> variant(theme.VariantPrimary)
    |> appearance(theme.AppearanceLight)
    |> size(theme.SizeXs)
    |> view_button([
      attr.attribute("aria-label", inc_lbl),
      event.on_click(s.on_increment),
    ])
  let qty_cls = w_cls <> " text-center font-extrabold text-ink tabular-nums"
  ui.div(ui.styled("flex items-center shrink-0 " <> gap_cls), [], [
    dec_btn,
    ui.span(ui.styled(qty_cls), [], [text(int.to_string(s.qty))]),
    inc_btn,
  ])
}

fn search_right_slot(s: SearchField(msg)) -> Element(msg) {
  case s.val == "", s.shortcut {
    True, Some(key) ->
      ui.span(
        ui.styled(
          "pointer-events-none absolute right-2.5 top-1/2 "
          <> "-translate-y-1/2",
        ),
        [],
        [kbd(key)],
      )
    True, None -> element.none()
    False, _ ->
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
          attr.attribute("aria-label", s.clear_label),
          event.on_click(s.on_val("")),
        ],
        [lucide.close(16)],
      )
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
