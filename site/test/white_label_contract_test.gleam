//// White-Label Contract Test for `gbr_ui_site` v2.0:
//// Garante zero cores hardcoded em 100% das receitas semanticas `--gbr-*`
//// e em todas as classes CSS emitidas pelos modulos renderizados.

import gleam/list
import gleam/option.{None}
import gleam/string
import gleeunit/should
import lustre/element

import gbr/ui/lustre
import gbr/ui/site/action
import gbr/ui/site/cta
import gbr/ui/site/faq
import gbr/ui/site/features
import gbr/ui/site/hero
import gbr/ui/site/i18n
import gbr/ui/site/layout
import gbr/ui/site/legal
import gbr/ui/site/navigation
import gbr/ui/site/pricing
import gbr/ui/site/proof
import gbr/ui/site/recipe
import gbr/ui/site/showcase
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
      recipe.contrast_card_theme(True),
      recipe.contrast_card_theme(False),
      recipe.calculator_card_theme(),
      recipe.pricing_card_theme(True),
      recipe.pricing_card_theme(False),
      recipe.input_theme(),
      recipe.cta_banner_theme(),
      recipe.legal_notice_theme(),
      recipe.cookie_bar_theme(),
      recipe.footer_theme(),
      recipe.surface_band_theme(recipe.CanvasTone),
      recipe.surface_band_theme(recipe.SurfaceTone),
      recipe.surface_band_theme(recipe.SubtleTone),
      recipe.surface_band_theme(recipe.BrandTintTone),
      recipe.surface_band_theme(recipe.AnchorTone),
    ]
    |> list.map(paint_classes)

  [ctas, badges, statics]
  |> list.flatten()
  |> list.each(assert_no_hardcoded_palette)
}

pub fn rendered_site_classes_are_white_label_test() {
  let en = i18n.en_us()
  let link = navigation.NavLink("Pricing", "#pricing", False)
  let act = action.LinkAction("Start", "#pricing", False)
  let footer_col = navigation.FooterColumn("Col", [link])
  let sections =
    list.append(hero_and_feature_nodes(act), commercial_nodes(en, act))
  let html =
    layout.page_shell(sections)
    |> layout.with_skip_link(en.skip_to_content)
    |> layout.with_top_bar(navigation.announcement_bar("New", "News", [link]))
    |> layout.with_header(
      navigation.navbar(lustre.text("B"), [link], en)
      |> navigation.with_nav_cta(act)
      |> navigation.with_theme_toggle(False, "t")
      |> navigation.with_mobile_trigger("m")
      |> navigation.view_navbar(),
    )
    |> layout.with_footer(
      navigation.footer(lustre.text("B"), "D", "C")
      |> navigation.with_footer_columns([footer_col])
      |> navigation.view_footer(),
    )
    |> layout.view_shell()
    |> element.to_string()

  extract_class_values(html)
  |> list.each(assert_no_hardcoded_palette)
}

fn hero_and_feature_nodes(act) {
  [
    hero.split("A ", "B", "Sub", lustre.text("P"))
      |> hero.with_eyebrow("Tag")
      |> hero.with_actions(act, None)
      |> hero.with_trust_items(["Fast"])
      |> hero.view_hero(),
    features.contrast_grid(
      features.ContrastColumn("Old", "T1", "S1", ["I1"]),
      features.ContrastColumn("New", "T2", "S2", ["I2"]),
    ),
    features.bento_grid([
      features.bento_item(lustre.text("i"), "T", "D")
      |> features.with_bento_tag("Tag")
      |> features.with_bento_highlighted(True),
    ]),
    features.step_timeline([features.StepItem(1, "24h", "Go", "Now")]),
    showcase.product_showcase("Demo", [
      showcase.tab(
        "a",
        "Tab",
        True,
        "a",
        showcase.device_frame(lustre.text("C"))
          |> showcase.with_url_bar("app.example.com")
          |> showcase.view_frame(),
      ),
    ]),
  ]
}

fn commercial_nodes(en, act) {
  [
    pricing.pricing_grid([
      pricing.plan("p", "Pro", "$99", act)
      |> pricing.with_plan_featured("Best")
      |> pricing.with_plan_features(["F1"]),
    ]),
    pricing.comparison_table(en, ["Pro"], [
      pricing.ComparisonRow("Sync", [pricing.CellIncluded]),
    ]),
    pricing.value_calculator_card(lustre.text("In"), lustre.text("Out")),
    proof.metric_strip([proof.MetricItem("99%", "Up", "SLA")]),
    proof.testimonial_grid([proof.TestimonialItem("Seg", "Q", "A", "R")]),
    faq.faq_list([faq.FaqItem("Q?", "A.")], en),
    cta.banner("H", "S", act) |> cta.view_banner(),
    cta.lead_form("Lead", [], "Send", "go") |> cta.view_lead_form(),
    legal.legal_page("Legal", "2026", [legal.LegalSection("1", ["P"])], en)
      |> legal.with_legal_notice("Notice")
      |> legal.view_legal(),
    legal.cookie_notice_bar("Msg", "Policy", "#/cookies", "Ok", "ack"),
  ]
}

fn extract_class_values(html: String) -> List(String) {
  case string.split(html, "class=\"") {
    [] -> []
    [_first, ..rest] ->
      list.filter_map(rest, fn(chunk) {
        case string.split_once(chunk, "\"") {
          Ok(#(val, _)) -> Ok(val)
          Error(_) -> Error(Nil)
        }
      })
  }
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
