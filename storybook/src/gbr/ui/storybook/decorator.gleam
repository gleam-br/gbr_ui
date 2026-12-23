//// GBR: UI Storybook Decorators — Superficies white-label Light/Dark.

import lustre/attribute as attr
import lustre/element.{type Element}

import gbr/ui/lustre as ui

/// Envolve uma story em uma superficie `--gbr-*` Light ou Dark.
pub fn surface(dark: Bool, padded: Bool, child: Element(msg)) -> Element(msg) {
  let mode_cls = case dark {
    True -> "dark bg-canvas text-ink"
    False -> "bg-canvas text-ink"
  }
  let pad_cls = case padded {
    True -> "p-6"
    False -> "p-0"
  }
  ui.div(
    ui.styled(
      "rounded-card border border-border " <> mode_cls <> " " <> pad_cls,
    ),
    [
      attr.attribute("data-theme", case dark {
        True -> "dark"
        False -> "light"
      }),
    ],
    [child],
  )
}

/// Renderiza uma story lado a lado em Light e Dark para auditoria WCAG.
pub fn split_light_dark(render_view: fn() -> Element(msg)) -> Element(msg) {
  ui.div(ui.styled("grid grid-cols-1 md:grid-cols-2 gap-4"), [], [
    surface(False, True, render_view()),
    surface(True, True, render_view()),
  ])
}
