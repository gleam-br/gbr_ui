//// GBR: UI Headless Popover — Menu flutuante ordenado (`role="menu"`).

import gleam/bool
import gleam/list
import gleam/option.{Some}

import lustre/attribute.{type Attribute} as a
import lustre/element.{type Element}

import gbr/ui/lustre.{type UILustre}
import gbr/ui/lustre/token/display
import gbr/ui/theme.{type Recipe, type UITheme}

/// Item ordenado do menu popover.
pub type MenuItem(msg) {
  MenuItem(id: String, content: Element(msg))
}

/// Modelo do popover headless.
pub opaque type Model {
  Model(open: Bool, theme: UITheme(UILustre))
}

/// Cria novo popover fechado preservando stacking `StackDropdown`.
pub fn new() -> Model {
  let structural =
    theme.recipe_new()
    |> theme.recipe_stacking(fn(st) { [display.stacking_token(st)] })

  let base_theme =
    theme.from_recipe(structural)
    |> theme.with_stacking(Some(theme.StackDropdown))

  Model(open: False, theme: base_theme)
}

pub fn with_open(model: Model, open: Bool) -> Model {
  Model(..model, open:)
}

pub fn with_theme(
  model: Model,
  map: fn(UITheme(UILustre)) -> UITheme(UILustre),
) -> Model {
  Model(..model, theme: map(model.theme))
}

/// Mescla uma receita visual preservando `StackDropdown`.
pub fn with_recipe(model: Model, recipe: Recipe(UILustre)) -> Model {
  Model(..model, theme: theme.merge_recipe(model.theme, recipe))
}

/// Renderiza um `<ul role="menu">` preservando exatamente a ordem da lista.
pub fn view_menu(
  model: Model,
  attrs: List(Attribute(msg)),
  header: List(Element(msg)),
  items: List(MenuItem(msg)),
  item_theme: UITheme(UILustre),
) -> Element(msg) {
  let Model(open:, theme:) = model
  use <- bool.guard(!open, element.none())

  let rendered =
    list.map(items, fn(item) {
      view_item(item_theme, [a.id(item.id)], [item.content])
    })

  lustre.ul(
    theme,
    [a.attribute("role", "menu"), ..attrs],
    list.append(header, rendered),
  )
}

/// Renderiza um `<li role="menuitem">` individual.
pub fn view_item(
  item_theme: UITheme(UILustre),
  attrs: List(Attribute(msg)),
  children: List(Element(msg)),
) -> Element(msg) {
  lustre.li(item_theme, [a.attribute("role", "menuitem"), ..attrs], children)
}
