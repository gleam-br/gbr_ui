//// GBR: UI Site Pricing — Planos, toggle de ciclo e tabela comparativa.

import gleam/list

import lustre/element.{type Element, text}
import lustre/event

import gbr/ui/data/table
import gbr/ui/headless/button
import gbr/ui/headless/switch
import gbr/ui/lustre as ui
import gbr/ui/site/icons
import gbr/ui/site/recipe
import gbr/ui/theme

/// Ciclo de cobranca SaaS.
pub type BillingCycle {
  Monthly
  Annual
}

/// Descritor de um plano de venda direta.
pub type PlanTier(msg) {
  PlanTier(
    name: String,
    tagline: String,
    price_label: String,
    period_label: String,
    features: List(String),
    cta_label: String,
    featured: Bool,
    featured_badge: String,
    on_select: msg,
  )
}

/// Linha da matriz comparativa de recursos.
pub type ComparisonRow {
  ComparisonRow(feature: String, values: List(String))
}

/// Toggle acessivel Mensal vs. Anual sobre `gbr/ui/headless/switch`.
pub fn billing_toggle(
  cycle: BillingCycle,
  monthly_label: String,
  annual_label: String,
  discount_badge: String,
  on_toggle: msg,
) -> Element(msg) {
  let sw = render_cycle_switch(cycle == Annual, on_toggle)
  ui.div(
    ui.styled("flex flex-wrap items-center justify-center gap-3 mb-10"),
    [],
    [
      ui.span(ui.styled("text-sm font-semibold text-ink"), [], [
        text(monthly_label),
      ]),
      sw,
      ui.span(ui.styled("text-sm font-semibold text-ink"), [], [
        text(annual_label),
      ]),
      ui.span(recipe.badge_theme(theme.VariantPrimary), [], [
        text(discount_badge),
      ]),
    ],
  )
}

/// Grade responsiva de planos comerciais.
pub fn pricing_grid(plans: List(PlanTier(msg))) -> Element(msg) {
  ui.div(
    ui.styled("grid grid-cols-1 md:grid-cols-3 gap-6 items-stretch"),
    [],
    list.map(plans, pricing_card),
  )
}

/// Card individual de plano com destaque opcional para recomendacao.
pub fn pricing_card(plan: PlanTier(msg)) -> Element(msg) {
  let badge_el = case plan.featured {
    False -> element.none()
    True ->
      ui.div(ui.styled("self-start"), [], [
        ui.span(recipe.badge_theme(theme.VariantSecondary), [], [
          text(plan.featured_badge),
        ]),
      ])
  }
  ui.article(recipe.pricing_card_theme(plan.featured), [], [
    badge_el,
    render_plan_header(plan),
    render_plan_price(plan),
    render_plan_features(plan.features),
    render_plan_cta(plan),
  ])
}

/// Matriz comparativa ordenada sobre `gbr/ui/data/table`.
pub fn comparison_table(
  plan_names: List(String),
  rows: List(ComparisonRow),
) -> Element(msg) {
  let themes =
    table.TableThemes(
      table: ui.styled("w-full text-sm text-left border-collapse"),
      head: ui.styled("border-b border-border bg-surface-subtle"),
      body: ui.styled("divide-y divide-border"),
      foot: theme.new(),
      head_row: theme.new(),
      data_row: ui.styled("hover:bg-surface-subtle/50"),
      head_cell: ui.styled("px-4 py-3 font-bold text-ink"),
      data_cell: ui.styled("px-4 py-3 text-ink-muted tabular-nums"),
    )
  let cols = ["Recurso", ..plan_names]
  let tbl =
    table.view(
      themes,
      [],
      cols,
      rows,
      text,
      fn(col, row) { render_cell_value(col, cols, row) },
      [],
    )
  let wrap_cls =
    "mt-12 overflow-x-auto rounded-card border border-border bg-surface"
  ui.div(ui.styled(wrap_cls), [], [tbl])
}

fn render_cycle_switch(is_annual: Bool, on_toggle: msg) -> Element(msg) {
  let thumb_pos = case is_annual {
    True -> "translate-x-5"
    False -> "translate-x-0.5"
  }
  let track_cls = case is_annual {
    True -> "bg-action-700"
    False -> "bg-surface-subtle border border-border"
  }
  switch.new(is_annual)
  |> switch.with_theme(fn(_) {
    ui.styled(
      "relative inline-flex h-7 w-12 items-center rounded-full "
      <> "transition-colors cursor-pointer "
      <> track_cls,
    )
  })
  |> switch.with_thumb_theme(fn(_) {
    ui.styled(
      "inline-block size-5 rounded-full bg-surface shadow-xs "
      <> "transition-transform "
      <> thumb_pos,
    )
  })
  |> switch.view([event.on_click(on_toggle)], [])
}

fn render_plan_header(plan: PlanTier(msg)) -> Element(msg) {
  ui.div(ui.styled("flex flex-col gap-1"), [], [
    ui.h3(ui.styled("text-xl font-extrabold text-ink"), [], [text(plan.name)]),
    ui.p(ui.styled("text-sm text-ink-muted"), [], [text(plan.tagline)]),
  ])
}

fn render_plan_price(plan: PlanTier(msg)) -> Element(msg) {
  ui.div(ui.styled("flex items-baseline gap-1"), [], [
    ui.span(ui.styled("text-4xl font-black text-ink tabular-nums"), [], [
      text(plan.price_label),
    ]),
    ui.span(ui.styled("text-sm text-ink-muted"), [], [
      text(plan.period_label),
    ]),
  ])
}

fn render_plan_features(items: List(String)) -> Element(msg) {
  ui.ul(
    ui.styled("flex flex-col gap-2.5 text-sm text-ink"),
    [],
    list.map(items, fn(feat) {
      ui.li(ui.styled("flex items-center gap-2"), [], [
        icons.check_included(16),
        text(feat),
      ])
    }),
  )
}

fn render_plan_cta(plan: PlanTier(msg)) -> Element(msg) {
  let #(variant, appearance) = case plan.featured {
    True -> #(theme.VariantPrimary, theme.AppearanceFilled)
    False -> #(theme.VariantDefault, theme.AppearanceOutline)
  }
  button.normal()
  |> button.with_theme(fn(_) {
    recipe.cta_button_theme(variant, appearance, theme.SizeLg, theme.StateIdle)
    |> theme.append_tokens([ui.Class("w-full mt-auto")])
  })
  |> button.view([event.on_click(plan.on_select)], [text(plan.cta_label)])
}

fn render_cell_value(
  col: String,
  cols: List(String),
  row: ComparisonRow,
) -> Element(msg) {
  case col == "Recurso" {
    True ->
      ui.strong(ui.styled("text-ink font-medium"), [], [text(row.feature)])
    False -> {
      let idx = find_index(cols, col, 0) - 1
      text(pick_at(row.values, idx, "-"))
    }
  }
}

fn find_index(items: List(String), target: String, idx: Int) -> Int {
  case items {
    [] -> -1
    [head, ..tail] ->
      case head == target {
        True -> idx
        False -> find_index(tail, target, idx + 1)
      }
  }
}

fn pick_at(items: List(String), target: Int, fallback: String) -> String {
  case items, target {
    [head, ..], 0 -> head
    [_, ..tail], n if n > 0 -> pick_at(tail, n - 1, fallback)
    _, _ -> fallback
  }
}
