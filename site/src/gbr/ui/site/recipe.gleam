//// GBR: UI Site Recipes — Receitas CVA 100% white-label sobre `--gbr-*`.

import gleam/option.{Some}

import gbr/ui/lustre.{type UILustre, Class}
import gbr/ui/theme.{
  type Recipe, type UIAppearance, type UISize, type UIState, type UITheme,
  type UIVariant, AppearanceFilled, AppearanceGhost, AppearanceLight,
  AppearanceOutline, StateDisabled, VariantPrimary, VariantSecondary,
}

/// Tom semantico de fundo para bandas horizontais de site institucional.
pub type SectionTone {
  CanvasTone
  SurfaceTone
  SubtleTone
  BrandTintTone
  AnchorTone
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

/// Tema para coluna de contraste (antes vs. depois).
pub fn contrast_card_theme(positive: Bool) -> UITheme(UILustre) {
  let cls = case positive {
    True -> "border-action-200 bg-action-50/45 shadow-sm"
    False -> "border-border bg-surface-subtle/70"
  }
  lustre.styled("flex flex-col gap-4 rounded-card border p-6 sm:p-7 " <> cls)
}

/// Tema para container de calculadora de ROI/valor.
pub fn calculator_card_theme() -> UITheme(UILustre) {
  lustre.styled(
    "grid grid-cols-1 lg:grid-cols-12 gap-6 rounded-card border "
    <> "border-border bg-surface p-6 sm:p-8 shadow-sm",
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
    theme.VariantWarning -> "bg-warn-50 text-warn-ink border-warn-200"
    theme.VariantError -> "bg-danger-50 text-danger-ink border-danger-200"
    theme.VariantInfo -> "bg-info-50 text-info-ink border-info-200"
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

/// Tema para aviso preliminar em paginas juridicas.
pub fn legal_notice_theme() -> UITheme(UILustre) {
  lustre.styled(
    "rounded-card border border-warn-200 bg-warn-50 px-5 py-4 "
    <> "text-xs sm:text-sm text-warn-ink leading-relaxed",
  )
}

/// Tema para banner discreto de aviso de cookies/armazenamento local.
pub fn cookie_bar_theme() -> UITheme(UILustre) {
  lustre.styled(
    "fixed bottom-4 left-4 right-4 z-50 mx-auto max-w-4xl rounded-card "
    <> "border border-border bg-surface/95 backdrop-blur-md p-4 shadow-xl",
  )
}

/// Tema para rodape institucional.
pub fn footer_theme() -> UITheme(UILustre) {
  lustre.styled("w-full border-t border-border bg-surface text-ink-muted")
}

/// Tema de fundo alternado tipado por secao.
pub fn surface_band_theme(tone: SectionTone) -> UITheme(UILustre) {
  case tone {
    CanvasTone -> lustre.styled("w-full bg-canvas text-ink")
    SurfaceTone ->
      lustre.styled("w-full bg-surface text-ink border-y border-border")
    SubtleTone ->
      lustre.styled("w-full bg-surface-subtle text-ink border-y border-border")
    BrandTintTone ->
      lustre.styled(
        "w-full bg-brand-50/60 text-ink border-y border-brand-200/60",
      )
    AnchorTone -> lustre.styled("w-full bg-anchor-900 text-anchor-ink")
  }
}

fn cta_design(
  variant: UIVariant,
  appearance: UIAppearance,
  state: UIState,
) -> List(UILustre) {
  let base = case variant, appearance {
    VariantPrimary, AppearanceFilled ->
      "bg-action-700 hover:bg-action-600 text-anchor-ink shadow-xs"
    VariantSecondary, AppearanceFilled ->
      "bg-brand-600 hover:bg-brand-700 text-anchor-ink shadow-xs"
    VariantPrimary, AppearanceLight ->
      "bg-action-50 hover:bg-action-100 text-action-ink border "
      <> "border-action-200"
    VariantSecondary, AppearanceLight ->
      "bg-brand-50 hover:bg-brand-100 text-brand-ink border border-brand-200"
    _, AppearanceOutline ->
      "bg-surface hover:bg-surface-subtle text-ink border border-border"
    _, AppearanceGhost -> "hover:bg-surface-subtle text-ink"
    _, _ -> "bg-anchor-900 hover:bg-anchor-950 text-anchor-ink"
  }
  case state {
    StateDisabled -> [Class(base <> " opacity-50 pointer-events-none")]
    _ -> [Class(base)]
  }
}

fn cta_size(size: UISize) -> List(UILustre) {
  case size {
    theme.SizeXxs | theme.SizeXs -> [Class("min-h-8 px-3 text-xs")]
    theme.SizeSm -> [Class("min-h-9 px-3.5 text-sm")]
    theme.SizeLg | theme.SizeXl | theme.SizeXxl -> [
      Class("min-h-12 px-6 text-base"),
    ]
    theme.SizeMd -> [Class("min-h-11 px-5 text-sm")]
  }
}
