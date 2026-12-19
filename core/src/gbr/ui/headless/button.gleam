//// GBR: UI Headless Button — Botao com semantica A11y derivada do `UIState`.

import gleam/option.{type Option}

import lustre/attribute.{type Attribute} as a
import lustre/element.{type Element}

import gbr/ui/lustre.{type UILustre}
import gbr/ui/theme.{type Recipe, type UITheme}

/// Modelo do botao headless.
pub opaque type Model {
  Model(kind: Kind, theme: UITheme(UILustre))
}

/// Tipo semantico do botao ou link estilizado como botao.
pub opaque type Kind {
  Submit
  Normal
  Reset
  Link(href: String, target: Option(String))
}

/// Cria um botao a partir do `Kind`.
pub fn new(kind: Kind) -> Model {
  Model(kind:, theme: theme.new())
}

/// Cria botao padrao (`type="button"`).
pub fn normal() -> Model {
  new(Normal)
}

/// Cria botao de envio (`type="submit"`).
pub fn submit() -> Model {
  new(Submit)
}

/// Cria botao de reset (`type="reset"`).
pub fn reset() -> Model {
  new(Reset)
}

/// Cria link estilizado como botao (`<a>`).
pub fn link(href: String, target: Option(String)) -> Model {
  new(Link(href:, target:))
}

/// Altera o `Kind` do botao.
pub fn with_type(model: Model, kind: Kind) -> Model {
  Model(..model, kind:)
}

/// Transforma o tema do botao.
pub fn with_theme(
  model: Model,
  map: fn(UITheme(UILustre)) -> UITheme(UILustre),
) -> Model {
  Model(..model, theme: map(model.theme))
}

/// Mescla uma receita visual ao botao.
pub fn with_recipe(model: Model, recipe: Recipe(UILustre)) -> Model {
  Model(..model, theme: theme.merge_recipe(model.theme, recipe))
}

/// Renderiza o botao derivando atributos A11y do `UIState` do tema.
pub fn view(
  model: Model,
  attributes attrs: List(Attribute(msg)),
  elements children: List(Element(msg)),
) -> Element(msg) {
  let Model(kind:, theme:) = model
  let state_attrs = state_to_attributes(theme.style(theme).state, kind)

  case kind {
    Link(href:, target:) ->
      view_link(theme, href, target, state_attrs, attrs, children)
    _ -> {
      let all_attrs = [a.type_(kind_to_string(kind)), ..state_attrs]
      lustre.button(theme, append_attrs(all_attrs, attrs), children)
    }
  }
}

fn view_link(
  theme: UITheme(UILustre),
  href: String,
  target: Option(String),
  state_attrs: List(Attribute(msg)),
  attrs: List(Attribute(msg)),
  children: List(Element(msg)),
) -> Element(msg) {
  let target_attr =
    target
    |> option.map(a.target)
    |> option.unwrap(a.none())
  let base = [a.href(href), target_attr]
  let all = append_attrs(base, append_attrs(state_attrs, attrs))
  lustre.a(theme, all, children)
}

fn state_to_attributes(
  state: theme.UIState,
  kind: Kind,
) -> List(Attribute(msg)) {
  case state, kind {
    theme.StateDisabled, Link(_, _) -> [a.attribute("aria-disabled", "true")]
    theme.StateDisabled, _ -> [a.disabled(True)]
    theme.StateLoading, _ -> [a.attribute("aria-busy", "true")]
    _, _ -> []
  }
}

fn append_attrs(
  prefix: List(Attribute(msg)),
  tail: List(Attribute(msg)),
) -> List(Attribute(msg)) {
  case prefix {
    [] -> tail
    [first, ..rest] -> [first, ..append_attrs(rest, tail)]
  }
}

fn kind_to_string(kind: Kind) -> String {
  case kind {
    Submit -> "submit"
    Normal -> "button"
    Reset -> "reset"
    Link(_, _) -> "button"
  }
}
