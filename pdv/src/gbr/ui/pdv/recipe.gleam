//// GBR: UI PDV Recipes — Receitas CVA white-label 100% sobre tokens `--gbr-*`.
////
//// ZERO cores hardcoded (`emerald-*`, `slate-*`, `#hex`): qualquer consumidor
//// altera a identidade visual sobrescrevendo variaveis CSS `--gbr-*`.

import gleam/option.{Some}

import gbr/ui/lustre.{type UILustre, Class, Classes}
import gbr/ui/pdv/status.{
  type StatusTone, Busy, Critical, Degraded, Healthy, Retrying,
}
import gbr/ui/theme.{
  type Recipe, type UIAppearance, type UIShape, type UISize, type UIState,
  type UITheme, type UIVariant, AppearanceFilled, AppearanceGhost,
  AppearanceLight, AppearanceOutline, StateDisabled, StateLoading, VariantError,
  VariantInfo, VariantPrimary, VariantSecondary, VariantSuccess, VariantWarning,
}

/// Receita CVA estatica para botoes tateis do PDV.
pub fn button_recipe() -> Recipe(UILustre) {
  theme.recipe_new()
  |> theme.recipe_with_base(button_base())
  |> theme.recipe_design(button_design)
  |> theme.recipe_size(button_size)
  |> theme.recipe_shape(button_shape)
}

/// Tema pronto para botao PDV com intencao semantica aplicada.
pub fn button_theme(
  variant: UIVariant,
  appearance: UIAppearance,
  size: UISize,
  state: UIState,
) -> UITheme(UILustre) {
  theme.from_recipe(button_recipe())
  |> theme.with_design(variant, appearance, state)
  |> theme.with_size(Some(size))
  |> theme.with_shape(Some(theme.ShapeRounded))
}

/// Receita CVA estatica para chips de filtro e seletores segmentados.
pub fn chip_recipe() -> Recipe(UILustre) {
  theme.recipe_new()
  |> theme.recipe_with_base(chip_base())
  |> theme.recipe_design(chip_design)
  |> theme.recipe_shape(button_shape)
}

/// Tema pronto para chip interativo.
pub fn chip_theme(active: Bool, variant: UIVariant) -> UITheme(UILustre) {
  let appearance = case active {
    True -> AppearanceFilled
    False -> AppearanceOutline
  }
  theme.from_recipe(chip_recipe())
  |> theme.with_design(variant, appearance, theme.StateIdle)
  |> theme.with_shape(Some(theme.ShapePill))
}

/// Receita CVA estatica para campos `<input>` e `<select>`.
pub fn input_recipe() -> Recipe(UILustre) {
  theme.recipe_new()
  |> theme.recipe_with_base(input_base())
  |> theme.recipe_design(input_design)
  |> theme.recipe_size(input_size)
}

/// Tema pronto para campo de entrada com estado de erro inline.
pub fn input_theme(has_error: Bool, size: UISize) -> UITheme(UILustre) {
  let variant = case has_error {
    True -> VariantError
    False -> theme.VariantDefault
  }
  theme.from_recipe(input_recipe())
  |> theme.with_variant(variant)
  |> theme.with_size(Some(size))
}

/// Tema CVA para superficies de cartao (`surface` + borda semantica).
pub fn surface_theme(elevated: Bool, padded: Bool) -> UITheme(UILustre) {
  theme.from_recipe(
    lustre.recipe_tokens([
      Class("rounded-card bg-surface border border-border text-ink"),
      Classes([#("shadow-sm", elevated), #("shadow-2xs", !elevated)]),
      Classes([#("p-4", padded)]),
    ]),
  )
}

/// Receita CVA para card de produto no catalogo PDV.
pub fn product_card_theme(
  selected: Bool,
  out_of_stock: Bool,
) -> UITheme(UILustre) {
  let state_cls = case out_of_stock, selected {
    True, _ -> "opacity-60 border-dashed border-border bg-surface-subtle/60"
    False, True -> "border-brand-500 ring-2 ring-brand-500/25 bg-brand-50/40"
    False, False -> "border-border bg-surface hover:border-action-600/50"
  }
  lustre.styled(
    "flex flex-col justify-between rounded-card border shadow-2xs "
    <> "transition-all overflow-hidden "
    <> state_cls,
  )
}

/// Tema white-label para hints de atalho de teclado (`<kbd>`).
pub fn kbd_theme() -> UITheme(UILustre) {
  lustre.styled(
    "hidden md:inline-flex items-center justify-center rounded border "
    <> "border-border bg-surface-subtle px-1.5 py-0.5 text-[10px] font-mono "
    <> "font-bold text-ink-muted leading-none",
  )
}

/// Receita CVA para banners operacionais.
pub fn banner_recipe() -> Recipe(UILustre) {
  theme.recipe_new()
  |> theme.recipe_with_base([
    Class(
      "flex flex-wrap items-center justify-between gap-2 rounded-btn "
      <> "border px-3.5 py-2.5 text-sm",
    ),
  ])
  |> theme.recipe_design(banner_design)
}

/// Tema pronto para banner operacional.
pub fn banner_theme(variant: UIVariant) -> UITheme(UILustre) {
  theme.from_recipe(banner_recipe())
  |> theme.with_variant(variant)
}

/// Receita CVA para badges/etiquetas semanticas.
pub fn badge_recipe() -> Recipe(UILustre) {
  theme.recipe_new()
  |> theme.recipe_with_base([
    Class(
      "inline-flex items-center gap-1 rounded-full px-2.5 py-0.5 "
      <> "text-xs font-semibold tabular-nums whitespace-nowrap",
    ),
  ])
  |> theme.recipe_design(badge_design)
}

/// Tema pronto para badge.
pub fn badge_theme(
  variant: UIVariant,
  appearance: UIAppearance,
) -> UITheme(UILustre) {
  theme.from_recipe(badge_recipe())
  |> theme.with_design(variant, appearance, theme.StateIdle)
}

/// Tema semantico white-label para indicador de status (`--gbr-status-*`).
pub fn status_dot_theme(tone: StatusTone, pulse: Bool) -> UITheme(UILustre) {
  let color = case tone {
    Healthy -> "bg-status-ok"
    Busy -> "bg-status-busy"
    Degraded -> "bg-status-warn"
    Retrying -> "bg-status-retry"
    Critical -> "bg-status-error"
  }
  theme.from_recipe(
    lustre.recipe_tokens([
      Class("inline-block size-2.5 shrink-0 rounded-full"),
      Class(color),
      Classes([#("animate-pulse", pulse)]),
    ]),
  )
}

/// Tema para modal overlay `<dialog>`.
pub fn modal_theme() -> UITheme(UILustre) {
  lustre.styled(
    "fixed inset-0 z-50 m-0 flex h-dvh w-screen max-w-none max-h-none "
    <> "items-center justify-center bg-anchor-950/75 p-3 sm:p-6 "
    <> "backdrop-blur-xs",
  )
}

/// Tema para backdrop de drawer lateral/inferior.
pub fn drawer_backdrop_theme() -> UITheme(UILustre) {
  lustre.styled("fixed inset-0 z-50 bg-anchor-950/60 backdrop-blur-xs")
}

/// Tema para painel interno do drawer.
pub fn drawer_panel_theme() -> UITheme(UILustre) {
  lustre.styled(
    "bg-surface text-ink border-border border shadow-2xl p-4 flex flex-col "
    <> "gap-3",
  )
}

/// Tema para header ancorado white-label (`--gbr-anchor-*`).
pub fn header_theme() -> UITheme(UILustre) {
  lustre.styled(
    "sticky top-0 z-30 shrink-0 w-full bg-anchor-900 text-anchor-ink "
    <> "border-b border-anchor-ink/10 shadow-xs",
  )
}

/// Tema para wrapper interno do header (altura tatil 56px).
pub fn header_wrapper_theme() -> UITheme(UILustre) {
  lustre.styled(
    "mx-auto flex h-14 w-full items-center justify-between gap-2 px-3 sm:px-4",
  )
}

/// Tema para barra de navegacao inferior fixa mobile (`<md`).
pub fn bottom_nav_theme() -> UITheme(UILustre) {
  lustre.styled(
    "md:hidden fixed inset-x-0 bottom-0 z-30 grid grid-cols-5 "
    <> "border-t border-border bg-surface/95 backdrop-blur-sm "
    <> "pb-[env(safe-area-inset-bottom)] shadow-lg",
  )
}

/// Tema para o shell principal do aplicativo PDV.
pub fn app_shell_theme() -> UITheme(UILustre) {
  lustre.styled("bg-canvas text-ink")
}

/// Tema para a grade adaptativa do Split Cockpit (62/38 em `lg+`).
pub fn cockpit_grid_theme() -> UITheme(UILustre) {
  lustre.styled(
    "relative flex-1 min-h-0 grid grid-cols-1 "
    <> "lg:grid-cols-[minmax(0,1fr)_400px] "
    <> "xl:grid-cols-[minmax(0,1fr)_430px] overflow-hidden",
  )
}

/// Tema para container de comprovante termico 58mm/80mm.
pub fn receipt_card_theme() -> UITheme(UILustre) {
  lustre.styled(
    "w-full max-w-md max-h-[90dvh] overflow-y-auto rounded-card "
    <> "bg-surface text-ink border border-border shadow-2xl p-5 "
    <> "flex flex-col gap-4",
  )
}

// --- Internal ---------------------------------------------------------------

fn button_base() -> List(UILustre) {
  [
    Class(
      "inline-flex items-center justify-center gap-2 font-semibold "
      <> "transition-colors select-none touch-manipulation cursor-pointer "
      <> "focus-visible:outline-2 focus-visible:outline-offset-2 "
      <> "focus-visible:outline-brand-600",
    ),
  ]
}

fn button_design(
  variant: UIVariant,
  appearance: UIAppearance,
  state: UIState,
) -> List(UILustre) {
  let state_cls = case state {
    StateDisabled -> "opacity-45 pointer-events-none cursor-not-allowed"
    StateLoading -> "opacity-75 cursor-wait"
    _ -> "active:scale-[0.98]"
  }
  let color_cls = case variant, appearance {
    VariantPrimary, AppearanceFilled ->
      "bg-action-700 text-anchor-ink hover:bg-action-600 shadow-xs"
    VariantSecondary, AppearanceFilled ->
      "bg-brand-600 text-anchor-ink hover:bg-brand-700 shadow-xs"
    VariantPrimary, AppearanceLight ->
      "bg-action-50 text-action-ink hover:bg-action-100 border "
      <> "border-action-200"
    VariantSecondary, AppearanceLight ->
      "bg-brand-50 text-brand-ink hover:bg-brand-100 border border-brand-200"
    VariantError, AppearanceFilled ->
      "bg-danger-700 text-anchor-ink hover:bg-danger-800 shadow-xs"
    VariantError, AppearanceLight ->
      "bg-danger-50 text-danger-ink hover:bg-danger-200/50 border "
      <> "border-danger-200"
    VariantWarning, AppearanceLight ->
      "bg-warn-50 text-warn-ink border border-warn-200"
    _, AppearanceOutline ->
      "bg-surface text-ink border border-border hover:bg-surface-subtle"
    _, AppearanceGhost ->
      "bg-transparent text-ink-muted hover:bg-surface-subtle hover:text-ink"
    _, _ -> "bg-anchor-900 text-anchor-ink hover:bg-anchor-950 shadow-xs"
  }
  [Class(color_cls), Class(state_cls)]
}

fn button_size(size: UISize) -> List(UILustre) {
  case size {
    theme.SizeXl -> [Class("min-h-13 px-5 text-base")]
    theme.SizeLg -> [Class("min-h-12 px-4 text-sm")]
    theme.SizeMd -> [Class("min-h-11 px-3.5 text-sm")]
    theme.SizeSm -> [Class("min-h-9 px-3 text-xs")]
    _ -> [Class("min-h-8 px-2.5 text-xs")]
  }
}

fn button_shape(shape: UIShape) -> List(UILustre) {
  case shape {
    theme.ShapePill -> [Class("rounded-full")]
    theme.ShapeCircle -> [Class("rounded-full aspect-square p-0")]
    theme.ShapeSharp -> [Class("rounded-none")]
    _ -> [Class("rounded-btn")]
  }
}

fn chip_base() -> List(UILustre) {
  [
    Class(
      "inline-flex items-center justify-center gap-1.5 min-h-9 px-3.5 "
      <> "text-xs sm:text-sm font-semibold whitespace-nowrap "
      <> "transition-colors select-none touch-manipulation cursor-pointer "
      <> "focus-visible:outline-2 focus-visible:outline-offset-2 "
      <> "focus-visible:outline-brand-600",
    ),
  ]
}

fn chip_design(
  variant: UIVariant,
  appearance: UIAppearance,
  _state: UIState,
) -> List(UILustre) {
  let cls = case variant, appearance {
    VariantSecondary, AppearanceFilled ->
      "bg-brand-600 text-anchor-ink border border-brand-600 shadow-2xs"
    VariantPrimary, AppearanceFilled ->
      "bg-action-700 text-anchor-ink border border-action-700 shadow-2xs"
    _, AppearanceFilled ->
      "bg-anchor-900 text-anchor-ink border border-anchor-900 shadow-2xs"
    _, _ ->
      "bg-surface text-ink-muted border border-border "
      <> "hover:bg-surface-subtle hover:text-ink"
  }
  [Class(cls)]
}

fn input_base() -> List(UILustre) {
  [
    Class(
      "w-full rounded-input bg-surface text-ink placeholder:text-ink-muted "
      <> "border transition-colors focus:outline-none focus:ring-2",
    ),
  ]
}

fn input_design(
  variant: UIVariant,
  _appearance: UIAppearance,
  _state: UIState,
) -> List(UILustre) {
  case variant {
    VariantError -> [
      Class("border-danger-700 focus:border-danger-700 focus:ring-danger-200"),
    ]
    _ -> [
      Class("border-border focus:border-action-700 focus:ring-action-200"),
    ]
  }
}

fn input_size(size: UISize) -> List(UILustre) {
  case size {
    theme.SizeLg -> [Class("min-h-12 px-3.5 text-base")]
    theme.SizeSm -> [Class("min-h-9 px-2.5 text-xs")]
    _ -> [Class("min-h-11 px-3 text-sm")]
  }
}

fn banner_design(
  variant: UIVariant,
  _appearance: UIAppearance,
  _state: UIState,
) -> List(UILustre) {
  let cls = case variant {
    VariantSuccess -> "border-action-200 bg-action-50 text-action-ink"
    VariantWarning -> "border-warn-200 bg-warn-50 text-warn-ink"
    VariantError -> "border-danger-200 bg-danger-50 text-danger-ink"
    VariantInfo -> "border-info-200 bg-info-50 text-info-ink"
    _ -> "border-border bg-surface-subtle text-ink"
  }
  [Class(cls)]
}

fn badge_design(
  variant: UIVariant,
  appearance: UIAppearance,
  _state: UIState,
) -> List(UILustre) {
  let cls = case variant, appearance {
    VariantSecondary, AppearanceFilled -> "bg-brand-600 text-anchor-ink"
    VariantPrimary, AppearanceFilled -> "bg-action-700 text-anchor-ink"
    VariantError, AppearanceFilled -> "bg-danger-700 text-anchor-ink"
    VariantSuccess, _ -> "bg-action-50 text-action-ink border border-action-200"
    VariantWarning, _ -> "bg-warn-50 text-warn-ink border border-warn-200"
    VariantError, _ -> "bg-danger-50 text-danger-ink border border-danger-200"
    VariantInfo, _ -> "bg-info-50 text-info-ink border border-info-200"
    VariantSecondary, _ -> "bg-brand-50 text-brand-ink border border-brand-200"
    _, _ -> "bg-surface-subtle text-ink-muted border border-border"
  }
  [Class(cls)]
}
