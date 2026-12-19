//// GBR: UI Site Recipes — Receitas CVA 100% white-label sobre `--gbr-*`.

import gleam/option.{Some}

import gbr/ui/lustre.{type UILustre, Class}
import gbr/ui/theme.{
  type Recipe, type UIAppearance, type UISize, type UIState, type UITheme,
  type UIVariant, AppearanceFilled, AppearanceGhost, AppearanceLight,
  AppearanceOutline, StateDisabled, VariantPrimary, VariantSecondary,
}

/// Receita CVA estatica para CTAs e botoes institucionais.
pub fn cta_button_recipe() -> Recipe(UILustre) {
  theme.recipe_new()
  |> theme.recipe_with_base([
    Class(
      "inline-flex items-center justify-center gap-2 rounded-btn font-semibold "
      <> "transition-colors cursor-pointer select-none whitespace-nowrap "
      <> "focus-visible:outline-2 focus-visible:outline-offset-2 "
      <> "focus-visible:outline-brand-600",
    ),
  ])
  |> theme.recipe_design(cta_design)
  |> theme.recipe_size(cta_size)
}

/// Tema pronto para botao CTA.
pub fn cta_button_theme(
  variant: UIVariant,
  appearance: UIAppearance,
  size: UISize,
  state: UIState,
) -> UITheme(UILustre) {
  theme.from_recipe(cta_button_recipe())
  |> theme.with_design(variant, appearance, state)
  |> theme.with_size(Some(size))
}

/// Tema para navbar sticky translucida.
pub fn navbar_theme() -> UITheme(UILustre) {
  lustre.styled(
    "sticky top-0 z-40 w-full border-b border-border "
    <> "bg-canvas/85 backdrop-blur-md",
  )
}

/// Tema para barra de anuncio/holding superior.
pub fn announcement_theme() -> UITheme(UILustre) {
  lustre.styled(
    "w-full border-b border-anchor-ink/10 bg-anchor-950 "
    <> "text-anchor-muted text-xs py-2",
  )
}

/// Tema para card de recurso ou bento grid.
pub fn bento_card_theme(highlighted: Bool) -> UITheme(UILustre) {
  let border_cls = case highlighted {
    True -> "border-brand-500/40 bg-brand-50/40"
    False -> "border-border bg-surface"
  }
  lustre.styled(
    "flex flex-col gap-3 rounded-card border p-6 shadow-2xs "
    <> "transition-colors "
    <> border_cls,
  )
}

/// Tema para card de plano na tabela de precos.
pub fn pricing_card_theme(featured: Bool) -> UITheme(UILustre) {
  let surface_cls = case featured {
    True -> "border-brand-600 ring-2 ring-brand-500/20 bg-surface shadow-lg"
    False -> "border-border bg-surface shadow-xs"
  }
  lustre.styled(
    "relative flex flex-col gap-5 rounded-card border p-6 sm:p-7 "
    <> surface_cls,
  )
}

/// Tema para badge editorial/promocional.
pub fn badge_theme(variant: UIVariant) -> UITheme(UILustre) {
  let cls = case variant {
    VariantPrimary -> "bg-action-50 text-action-ink border-action-200"
    VariantSecondary -> "bg-brand-50 text-brand-ink border-brand-200"
    _ -> "bg-surface-subtle text-ink-muted border-border"
  }
  lustre.styled(
    "inline-flex items-center gap-1.5 rounded-full border px-3 py-1 "
    <> "text-xs font-semibold tracking-wide "
    <> cls,
  )
}

/// Tema para campo de formulario de captura de lead.
pub fn input_theme() -> UITheme(UILustre) {
  lustre.styled(
    "w-full min-h-11 rounded-input border border-border bg-surface px-3.5 "
    <> "text-sm text-ink placeholder:text-ink-muted transition-colors "
    <> "focus:outline-none focus:border-brand-600 focus:ring-2 "
    <> "focus:ring-brand-200",
  )
}

/// Tema para banner final de conversao (`anchor-900`).
pub fn cta_banner_theme() -> UITheme(UILustre) {
  lustre.styled(
    "rounded-card bg-anchor-900 text-anchor-ink px-6 py-12 sm:px-12 sm:py-16 "
    <> "border border-anchor-ink/10 shadow-xl",
  )
}

/// Tema para rodape institucional.
pub fn footer_theme() -> UITheme(UILustre) {
  lustre.styled("w-full border-t border-border bg-surface text-ink-muted")
}

/// Tema de fundo alternado por secao.
pub fn surface_band_theme(tone: String) -> UITheme(UILustre) {
  case tone {
    "surface" ->
      lustre.styled("w-full bg-surface text-ink border-y border-border")
    "anchor" -> lustre.styled("w-full bg-anchor-950 text-anchor-ink")
    _ -> lustre.styled("w-full bg-canvas text-ink")
  }
}

fn cta_design(
  variant: UIVariant,
  appearance: UIAppearance,
  state: UIState,
) -> List(UILustre) {
  let state_cls = case state {
    StateDisabled -> "opacity-45 pointer-events-none"
    _ -> "active:scale-[0.98]"
  }
  let color_cls = case variant, appearance {
    VariantPrimary, AppearanceFilled ->
      "bg-action-700 text-anchor-ink hover:bg-action-600 shadow-sm"
    VariantSecondary, AppearanceFilled ->
      "bg-brand-600 text-anchor-ink hover:bg-brand-700 shadow-sm"
    VariantSecondary, AppearanceLight ->
      "bg-brand-50 text-brand-ink border border-brand-200 hover:bg-brand-100"
    _, AppearanceOutline ->
      "bg-surface text-ink border border-border hover:bg-surface-subtle"
    _, AppearanceGhost ->
      "bg-transparent text-ink-muted hover:bg-surface-subtle hover:text-ink"
    _, _ -> "bg-anchor-900 text-anchor-ink hover:bg-anchor-950 shadow-sm"
  }
  [Class(color_cls), Class(state_cls)]
}

fn cta_size(size: UISize) -> List(UILustre) {
  case size {
    theme.SizeXl -> [Class("min-h-13 px-7 text-base")]
    theme.SizeLg -> [Class("min-h-12 px-6 text-sm sm:text-base")]
    theme.SizeMd -> [Class("min-h-10 px-4 text-sm")]
    _ -> [Class("min-h-9 px-3.5 text-xs")]
  }
}
