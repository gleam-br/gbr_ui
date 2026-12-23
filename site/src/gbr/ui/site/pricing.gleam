//// GBR: UI Site Pricing — Planos, toggle, comparativo e calculadora de valor.

import gleam/list
import gleam/option.{type Option, None, Some}

import lustre/element.{type Element, text}
import lustre/event

import gbr/ui/data/table
import gbr/ui/headless/switch
import gbr/ui/lustre as ui
import gbr/ui/site/action.{type SiteAction}
import gbr/ui/site/i18n.{type SiteLabels}
import gbr/ui/site/icons
import gbr/ui/site/recipe
import gbr/ui/theme

/// Ciclo de cobranca SaaS.
pub type BillingCycle {
  Monthly
  Annual
}

/// Celula tipada da matriz comparativa (zero magic strings).
pub type ComparisonCell {
  CellIncluded
  CellExcluded
  CellText(String)
}

/// Linha da matriz comparativa de recursos.
pub type ComparisonRow {
  ComparisonRow(feature: String, cells: List(ComparisonCell))
}

/// Descritor pipeavel de um plano de venda direta.
pub opaque type PlanTier(msg) {
  PlanTier(
    id: String,
    name: String,
    tagline: String,
    price_label: String,
    period_label: String,
    savings_note: Option(String),
    secondary_note: Option(String),
    features: List(String),
    cta: SiteAction(msg),
    featured: Bool,
    featured_badge: String,
  )
}

pub fn plan(
  id: String,
  name: String,
  price_label: String,
  cta: SiteAction(msg),
) -> PlanTier(msg) {
  PlanTier(
    id: id,
    name: name,
    tagline: "",
    price_label: price_label,
    period_label: "",
    savings_note: None,
    secondary_note: None,
    features: [],
    cta: cta,
    featured: False,
    featured_badge: "",
  )
}

pub fn with_plan_tagline(p: PlanTier(msg), tagline: String) -> PlanTier(msg) {
  PlanTier(..p, tagline: tagline)
}

pub fn with_plan_period(p: PlanTier(msg), period: String) -> PlanTier(msg) {
  PlanTier(..p, period_label: period)
}

pub fn with_plan_note(p: PlanTier(msg), note: String) -> PlanTier(msg) {
  PlanTier(..p, savings_note: Some(note))
}

pub fn with_plan_secondary_note(
  p: PlanTier(msg),
  note: String,
) -> PlanTier(msg) {
  PlanTier(..p, secondary_note: Some(note))
}

pub fn with_plan_features(
  p: PlanTier(msg),
  features: List(String),
) -> PlanTier(msg) {
  PlanTier(..p, features: features)
}

pub fn with_plan_featured(p: PlanTier(msg), badge: String) -> PlanTier(msg) {
  PlanTier(..p, featured: True, featured_badge: badge)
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
pub fn pricing_card(p: PlanTier(msg)) -> Element(msg) {
  let badge_el = case p.featured {
    False -> element.none()
    True ->
      ui.div(ui.styled("self-start"), [], [
        ui.span(recipe.badge_theme(theme.VariantSecondary), [], [
          text(p.featured_badge),
        ]),
      ])
  }
  let sec_note = case p.secondary_note {
    None -> element.none()
    Some(n) ->
      ui.p(ui.styled("text-xs text-ink-muted text-center pt-1"), [], [text(n)])
  }
  ui.article(recipe.pricing_card_theme(p.featured), [], [
    badge_el,
    render_plan_header(p),
    render_plan_price(p),
    render_plan_features(p.features),
    ui.div(ui.styled("mt-auto pt-2 flex flex-col gap-1"), [], [
      render_plan_cta(p),
      sec_note,
    ]),
  ])
}

/// Matriz comparativa ordenada e internacionalizada sobre `gbr/ui/data/table`.
pub fn comparison_table(
  labels: SiteLabels,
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
      head_cell: ui.styled("px-4 py-3 font-bold text-ink whitespace-nowrap"),
      data_cell: ui.styled("px-4 py-3 text-ink-muted tabular-nums"),
    )
  let cols = [labels.comparison_feature_col, ..plan_names]
  let tbl =
    table.view(
      themes,
      [],
      cols,
      rows,
      text,
      fn(col, row) { render_cell_value(labels, col, cols, row) },
      [],
    )
  let wrap_cls =
    "mt-12 overflow-x-auto rounded-card border border-border bg-surface"
  ui.div(ui.styled(wrap_cls), [], [tbl])
}

/// Container estrutural para calculadoras interativas de ROI/economia.
pub fn value_calculator_card(
  controls_slot: Element(msg),
  result_slot: Element(msg),
) -> Element(msg) {
  ui.div(recipe.calculator_card_theme(), [], [
    ui.div(ui.styled("lg:col-span-7 flex flex-col gap-5"), [], [controls_slot]),
    ui.div(ui.styled("lg:col-span-5 flex flex-col"), [], [result_slot]),
  ])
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

fn render_plan_header(p: PlanTier(msg)) -> Element(msg) {
  ui.div(ui.styled("flex flex-col gap-1"), [], [
    ui.h3(ui.styled("text-xl font-extrabold text-ink"), [], [text(p.name)]),
    ui.p(ui.styled("text-sm text-ink-muted"), [], [text(p.tagline)]),
  ])
}

fn render_plan_price(p: PlanTier(msg)) -> Element(msg) {
  let note_el = case p.savings_note {
    None -> element.none()
    Some(n) ->
      ui.span(ui.styled("text-xs font-semibold text-action-ink"), [], [text(n)])
  }
  ui.div(ui.styled("flex flex-col gap-1"), [], [
    ui.div(ui.styled("flex items-baseline gap-1"), [], [
      ui.span(ui.styled("text-4xl font-black text-ink tabular-nums"), [], [
        text(p.price_label),
      ]),
      ui.span(ui.styled("text-sm text-ink-muted"), [], [text(p.period_label)]),
    ]),
    note_el,
  ])
}

fn render_plan_features(items: List(String)) -> Element(msg) {
  ui.ul(
    ui.styled("flex flex-col gap-2.5 text-sm text-ink"),
    [],
    list.map(items, fn(feat) {
      ui.li(ui.styled("flex items-start gap-2"), [], [
        ui.span(ui.styled("text-action-ink shrink-0 mt-0.5"), [], [
          icons.check_included(16),
        ]),
        text(feat),
      ])
    }),
  )
}

fn render_plan_cta(p: PlanTier(msg)) -> Element(msg) {
  let #(variant, appearance) = case p.featured {
    True -> #(theme.VariantPrimary, theme.AppearanceFilled)
    False -> #(theme.VariantDefault, theme.AppearanceOutline)
  }
  action.cta(p.cta)
  |> action.variant(variant)
  |> action.appearance(appearance)
  |> action.size(theme.SizeLg)
  |> action.full_width(True)
  |> action.view([])
}

fn render_cell_value(
  labels: SiteLabels,
  col: String,
  cols: List(String),
  row: ComparisonRow,
) -> Element(msg) {
  case col == labels.comparison_feature_col {
    True ->
      ui.strong(ui.styled("text-ink font-medium"), [], [text(row.feature)])
    False -> {
      let idx = find_index(cols, col, 0) - 1
      case pick_cell(row.cells, idx) {
        CellIncluded ->
          ui.span(ui.styled("inline-flex items-center text-action-ink"), [], [
            icons.check(16),
            ui.span(ui.styled("sr-only"), [], [text(labels.included_sr)]),
          ])
        CellExcluded ->
          ui.span(ui.styled("inline-flex items-center text-ink-muted/60"), [], [
            icons.minus(16),
            ui.span(ui.styled("sr-only"), [], [text(labels.excluded_sr)]),
          ])
        CellText(val) -> text(val)
      }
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

fn pick_cell(items: List(ComparisonCell), target: Int) -> ComparisonCell {
  case items, target {
    [head, ..], 0 -> head
    [_, ..tail], n if n > 0 -> pick_cell(tail, n - 1)
    _, _ -> CellText("-")
  }
}
