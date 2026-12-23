//// White-Label Contract Test (Principio 7 — Arquitetura com Imposicao
//// Automatizada):
//// Garante que 100% das receitas de `gbr_ui_pdv` v2.0 emitem EXCLUSIVAMENTE
//// tokens semanticos `--gbr-*`, proibindo cores hardcoded.

import gleam/list
import gleam/string
import gleeunit/should

import gbr/ui/lustre
import gbr/ui/pdv/recipe
import gbr/ui/pdv/status
import gbr/ui/theme

const forbidden_palette_fragments = [
  "emerald-", "amber-", "orange-", "rose-", "slate-", "gray-", "zinc-",
  "neutral-", "stone-", "red-", "green-", "blue-", "indigo-", "violet-",
  "purple-", "pink-", "yellow-", "lime-", "teal-", "cyan-", "sky-", "navy-",
  "text-white", "bg-white", "bg-black", "text-black", "#", "rgb(", "hsl(",
]

pub fn button_and_chip_recipes_are_white_label_test() {
  let classes =
    list.flat_map(all_variants(), fn(v) {
      list.flat_map(all_appearances(), fn(a) {
        list.flat_map(all_states(), fn(st) {
          list.map(all_sizes(), fn(sz) {
            paint_classes(recipe.button_theme(v, a, sz, st))
          })
        })
      })
    })
  let chips =
    list.flat_map(all_variants(), fn(v) {
      list.map([True, False], fn(active) {
        paint_classes(recipe.chip_theme(active, v))
      })
    })
  list.each(list.append(classes, chips), assert_no_hardcoded_palette)
}

pub fn badge_banner_input_status_and_layout_recipes_are_white_label_test() {
  let badges =
    list.flat_map(all_variants(), fn(v) {
      list.map(all_appearances(), fn(a) {
        paint_classes(recipe.badge_theme(v, a))
      })
    })
  let banners =
    list.map(all_variants(), fn(v) { paint_classes(recipe.banner_theme(v)) })
  let inputs =
    list.flat_map([True, False], fn(err) {
      list.map(all_sizes(), fn(sz) {
        paint_classes(recipe.input_theme(err, sz))
      })
    })
  let dots =
    list.flat_map(all_tones(), fn(tone) {
      list.map([True, False], fn(pulse) {
        paint_classes(recipe.status_dot_theme(tone, pulse))
      })
    })
  let statics =
    [
      recipe.surface_theme(True, True),
      recipe.surface_theme(False, False),
      recipe.product_card_theme(True, False),
      recipe.product_card_theme(False, False),
      recipe.product_card_theme(False, True),
      recipe.kbd_theme(),
      recipe.modal_theme(),
      recipe.drawer_backdrop_theme(),
      recipe.drawer_panel_theme(),
      recipe.header_theme(),
      recipe.header_wrapper_theme(),
      recipe.bottom_nav_theme(),
      recipe.app_shell_theme(),
      recipe.cockpit_grid_theme(),
      recipe.receipt_card_theme(),
    ]
    |> list.map(paint_classes)

  [badges, banners, inputs, dots, statics]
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

fn all_tones() -> List(status.StatusTone) {
  [
    status.Healthy,
    status.Busy,
    status.Degraded,
    status.Retrying,
    status.Critical,
  ]
}
