//// White-Label Contract Test for `gbr_ui_site` v1.0:
//// Garante zero cores hardcoded em 100% das receitas semanticas `--gbr-*`.

import gleam/list
import gleam/string
import gleeunit/should

import gbr/ui/lustre
import gbr/ui/site/recipe
import gbr/ui/theme

const forbidden_palette_fragments = [
  "emerald-", "amber-", "orange-", "rose-", "slate-", "gray-", "zinc-",
  "neutral-", "stone-", "red-", "green-", "blue-", "indigo-", "violet-",
  "purple-", "pink-", "yellow-", "lime-", "teal-", "cyan-", "sky-", "navy-",
  "text-white", "bg-white", "bg-black", "text-black", "#", "rgb(", "hsl(",
]

pub fn all_site_recipes_are_strictly_white_label_test() {
  let ctas =
    list.flat_map(all_variants(), fn(v) {
      list.flat_map(all_appearances(), fn(a) {
        list.flat_map(all_states(), fn(st) {
          list.map(all_sizes(), fn(sz) {
            paint_classes(recipe.cta_button_theme(v, a, sz, st))
          })
        })
      })
    })
  let badges =
    list.map(all_variants(), fn(v) { paint_classes(recipe.badge_theme(v)) })
  let statics =
    [
      recipe.navbar_theme(),
      recipe.announcement_theme(),
      recipe.bento_card_theme(True),
      recipe.bento_card_theme(False),
      recipe.pricing_card_theme(True),
      recipe.pricing_card_theme(False),
      recipe.input_theme(),
      recipe.cta_banner_theme(),
      recipe.footer_theme(),
      recipe.surface_band_theme("canvas"),
      recipe.surface_band_theme("surface"),
      recipe.surface_band_theme("anchor"),
    ]
    |> list.map(paint_classes)

  [ctas, badges, statics]
  |> list.flatten()
  |> list.each(assert_no_hardcoded_palette)
}

fn paint_classes(t: theme.UITheme(lustre.UILustre)) -> String {
  t |> theme.paint() |> lustre.sort_tailwind_classes()
}

fn assert_no_hardcoded_palette(class_str: String) -> Nil {
  list.each(forbidden_palette_fragments, fn(bad) {
    string.contains(class_str, bad)
    |> should.be_false()
  })
}

fn all_variants() -> List(theme.UIVariant) {
  [
    theme.VariantDefault,
    theme.VariantPrimary,
    theme.VariantSecondary,
    theme.VariantTertiary,
    theme.VariantSuccess,
    theme.VariantWarning,
    theme.VariantError,
    theme.VariantInfo,
  ]
}

fn all_appearances() -> List(theme.UIAppearance) {
  [
    theme.AppearanceDefault,
    theme.AppearanceFilled,
    theme.AppearanceGhost,
    theme.AppearanceLight,
    theme.AppearanceOutline,
  ]
}

fn all_states() -> List(theme.UIState) {
  [
    theme.StateIdle,
    theme.StateLoading,
    theme.StateDisabled,
    theme.StatePressed,
  ]
}

fn all_sizes() -> List(theme.UISize) {
  [
    theme.SizeXxs,
    theme.SizeXs,
    theme.SizeSm,
    theme.SizeMd,
    theme.SizeLg,
    theme.SizeXl,
    theme.SizeXxl,
  ]
}
