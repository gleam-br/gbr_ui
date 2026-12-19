//// GBR: UI Site Layout — Shell vertical e bandas editoriais centralizadas.

import lustre/attribute as attr
import lustre/element.{type Element}

import gbr/ui/layout/container
import gbr/ui/layout/shell
import gbr/ui/lustre as ui
import gbr/ui/site/recipe
import gbr/ui/theme

/// Tom de fundo de uma secao institucional.
pub type SectionTone {
  CanvasTone
  SurfaceTone
  AnchorTone
}

/// Shell raiz de site institucional (`min-h-dvh`).
pub fn page_shell(children: List(Element(msg))) -> Element(msg) {
  shell.page_flow()
  |> shell.with_recipe(ui.recipe_class(
    "bg-canvas text-ink antialiased selection:bg-brand-500 "
    <> "selection:text-anchor-ink",
  ))
  |> shell.view([], children)
}

/// Banda horizontal com ancora `id`, fundo alternado e container `max-w-7xl`.
pub fn section_band(
  id: String,
  tone: SectionTone,
  children: List(Element(msg)),
) -> Element(msg) {
  let tone_key = case tone {
    CanvasTone -> "canvas"
    SurfaceTone -> "surface"
    AnchorTone -> "anchor"
  }
  let id_attr = case id {
    "" -> attr.none()
    v -> attr.id(v)
  }
  let inner =
    container.new()
    |> container.with_max_width(theme.SizeXxl)
    |> container.with_recipe(ui.recipe_class(
      "px-4 sm:px-6 lg:px-8 py-16 " <> "sm:py-24",
    ))
    |> container.view([], children)

  ui.section(recipe.surface_band_theme(tone_key), [id_attr], [inner])
}

/// Layout em 2 colunas responsivas dentro de uma secao.
pub fn split_band(left: Element(msg), right: Element(msg)) -> Element(msg) {
  ui.div(
    ui.styled("grid grid-cols-1 lg:grid-cols-2 gap-10 lg:gap-16 items-center"),
    [],
    [left, right],
  )
}
