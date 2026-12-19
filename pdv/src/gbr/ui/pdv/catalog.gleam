//// GBR: UI PDV Catalog — Grade, trilho de categorias e cards (Builder API).

import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}

import lustre/attribute as attr
import lustre/element.{type Element, text}
import lustre/event

import gbr/ui/headless/button
import gbr/ui/lustre as ui
import gbr/ui/pdv/control
import gbr/ui/pdv/density.{type Density, Comfortable, Compact}
import gbr/ui/pdv/feedback
import gbr/ui/pdv/i18n.{type PdvLabels}
import gbr/ui/pdv/recipe
import gbr/ui/theme

/// Estado tipado de disponibilidade de estoque (*Impossible States*).
pub type StockStatus {
  StockUntracked
  StockAvailable(label: String)
  StockLow(label: String)
  StockOut(label: String)
}

/// Descritor pipeavel de card de produto no catalogo PDV.
pub opaque type ProductCard(msg) {
  ProductCard(
    sku: String,
    name: String,
    emoji: String,
    price_label: String,
    qty_in_cart: Int,
    stock: StockStatus,
    density: Density,
    shortcut: Option(String),
    on_add: msg,
    on_remove: Option(msg),
  )
}

pub fn card(
  sku: String,
  name: String,
  price_label: String,
  on_add: msg,
) -> ProductCard(msg) {
  ProductCard(
    sku: sku,
    name: name,
    emoji: "",
    price_label: price_label,
    qty_in_cart: 0,
    stock: StockUntracked,
    density: Comfortable,
    shortcut: None,
    on_add: on_add,
    on_remove: None,
  )
}

pub fn with_emoji(c: ProductCard(msg), emoji: String) -> ProductCard(msg) {
  ProductCard(..c, emoji: emoji)
}

pub fn with_qty(
  c: ProductCard(msg),
  qty: Int,
  on_remove: msg,
) -> ProductCard(msg) {
  ProductCard(..c, qty_in_cart: qty, on_remove: Some(on_remove))
}

pub fn with_stock(c: ProductCard(msg), stock: StockStatus) -> ProductCard(msg) {
  ProductCard(..c, stock: stock)
}

pub fn with_density(c: ProductCard(msg), d: Density) -> ProductCard(msg) {
  ProductCard(..c, density: d)
}

pub fn with_card_shortcut(
  c: ProductCard(msg),
  key: String,
) -> ProductCard(msg) {
  ProductCard(..c, shortcut: Some(key))
}

/// Trilho horizontal deslizavel de categorias (`[data-scroll="chips"]`).
pub fn category_rail(
  aria_label: String,
  children: List(Element(msg)),
) -> Element(msg) {
  let cls =
    "flex items-center gap-1.5 overflow-x-auto md:flex-wrap py-1 -mx-1 px-1"
  ui.div(
    ui.styled(cls),
    [
      attr.attribute("data-scroll", "chips"),
      attr.attribute("role", "group"),
      attr.attribute("aria-label", aria_label),
    ],
    children,
  )
}

/// Barra superior de busca + trilho de categorias.
pub fn filter_bar(
  search_el: Element(msg),
  categories_el: Element(msg),
) -> Element(msg) {
  ui.div(ui.styled("flex flex-col gap-2.5 shrink-0"), [], [
    ui.div(ui.styled("flex items-center gap-2"), [], [search_el]),
    categories_el,
  ])
}

/// Grade responsiva de produtos adaptada a `Density`.
pub fn product_grid(
  cards: List(ProductCard(msg)),
  d: Density,
  labels: PdvLabels,
) -> Element(msg) {
  let grid_cls = case d {
    Comfortable ->
      "grid grid-cols-2 sm:grid-cols-3 xl:grid-cols-4 gap-2.5 sm:gap-3"
    Compact -> "grid grid-cols-2 sm:grid-cols-4 xl:grid-cols-5 gap-2"
  }
  let items = list.map(cards, fn(c) { view_card(with_density(c, d), labels) })
  ui.div(ui.styled(grid_cls), [], items)
}

/// Card de produto em `<article>` com botoes irmaos (zero `<button>` aninhado).
pub fn view_card(c: ProductCard(msg), labels: PdvLabels) -> Element(msg) {
  let out = is_out_of_stock(c.stock)
  let selected = !out && c.qty_in_cart > 0
  ui.article(recipe.product_card_theme(selected, out), [], [
    render_tap_area(c, selected, out),
    render_stepper_bar(c, selected, labels),
  ])
}

fn is_out_of_stock(stock: StockStatus) -> Bool {
  case stock {
    StockOut(_) -> True
    _ -> False
  }
}

fn render_tap_area(
  c: ProductCard(msg),
  selected: Bool,
  out: Bool,
) -> Element(msg) {
  let #(pad_cls, emoji_cls) = case c.density {
    Comfortable -> #("p-3 gap-1.5", "text-2xl leading-none")
    Compact -> #("p-2 gap-1", "text-lg leading-none")
  }
  let interact_cls = case out {
    True -> "cursor-not-allowed"
    False ->
      "cursor-pointer touch-manipulation active:bg-surface-subtle/70 "
      <> "focus-visible:outline-2 focus-visible:outline-brand-600"
  }
  let attrs = case out {
    True -> [attr.disabled(True)]
    False -> [event.on_click(c.on_add)]
  }
  let btn_cls =
    "flex flex-col text-left w-full flex-1 " <> pad_cls <> " " <> interact_cls
  button.normal()
  |> button.with_theme(fn(_) { ui.styled(btn_cls) })
  |> button.view(attrs, render_tap_content(c, selected, emoji_cls))
}

fn render_tap_content(
  c: ProductCard(msg),
  selected: Bool,
  emoji_cls: String,
) -> List(Element(msg)) {
  let qty_badge = case selected {
    False -> element.none()
    True ->
      feedback.badge(
        theme.VariantSecondary,
        theme.AppearanceFilled,
        int.to_string(c.qty_in_cart) <> "x",
      )
  }
  let key_el = case c.shortcut {
    None -> element.none()
    Some(k) -> control.kbd(k)
  }
  let price_cls = "mt-auto pt-1 flex items-center justify-between gap-1 w-full"
  [
    ui.div(ui.styled("flex items-start justify-between gap-1 w-full"), [], [
      ui.span(ui.styled(emoji_cls), [], [text(c.emoji)]),
      ui.div(ui.styled("flex items-center gap-1"), [], [key_el, qty_badge]),
    ]),
    ui.span(
      ui.styled("text-sm font-bold text-ink leading-snug line-clamp-2"),
      [],
      [text(c.name)],
    ),
    ui.div(ui.styled(price_cls), [], [
      ui.span(
        ui.styled("text-sm font-extrabold text-action-ink tabular-nums"),
        [],
        [text(c.price_label)],
      ),
      render_stock_hint(c.stock),
    ]),
  ]
}

fn render_stock_hint(stock: StockStatus) -> Element(msg) {
  case stock {
    StockUntracked -> element.none()
    StockAvailable(lbl) ->
      ui.span(
        ui.styled("text-[11px] font-medium text-ink-muted tabular-nums"),
        [],
        [text(lbl)],
      )
    StockLow(lbl) ->
      feedback.badge(theme.VariantWarning, theme.AppearanceLight, lbl)
    StockOut(lbl) ->
      feedback.badge(theme.VariantError, theme.AppearanceLight, lbl)
  }
}

fn render_stepper_bar(
  c: ProductCard(msg),
  selected: Bool,
  labels: PdvLabels,
) -> Element(msg) {
  case selected, c.on_remove {
    True, Some(on_rem) -> {
      let pad = case c.density {
        Comfortable -> "px-2 py-1.5"
        Compact -> "px-1.5 py-1"
      }
      let cls =
        "flex items-center justify-center border-t border-brand-200/70 "
        <> "bg-surface/90 "
        <> pad
      let stepper =
        control.qty_stepper(c.qty_in_cart, c.name, on_rem, c.on_add)
        |> control.with_stepper_labels(labels)
        |> control.with_stepper_density(c.density)
        |> control.view_stepper()
      ui.div(ui.styled(cls), [], [stepper])
    }
    _, _ -> element.none()
  }
}
